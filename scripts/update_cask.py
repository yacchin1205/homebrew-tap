#!/usr/bin/env python3
"""Write each cask in Casks/ for its project's latest release on GitHub.

The release's checksums.txt gives the sha256 of each Mac download. Run by
the update workflow, with the workflow's token in GITHUB_TOKEN.
Prints the casks it changed, with their versions, for the commit message.
"""
import json
import os
import pathlib
import sys
import urllib.request

CASKS = pathlib.Path(__file__).resolve().parent.parent / 'Casks'

QUARANTINE = '''  # The release binaries are not signed, and macOS refuses to run one that
  # carries the quarantine brew may set on a download. xattr -c clears the
  # attributes and, unlike -d, succeeds on a file that has none.
  postflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-cr", "{{staged_path}}"]
    end
  end
'''

PROJECTS = {
    'isotty': {
        'repo': 'yacchin1205/isotty',
        'asset': 'isotty_{version}_darwin_{arch}',
        'url': 'isotty_#{version}_darwin_#{arch}',
        'binary': '"isotty_#{version}_darwin_#{arch}", target: "isotty"',
        'desc': 'Keep risky tasks and coding agents in a disposable isolated environment',
        'caveats': '''
  caveats <<~EOS
    A daemon started by an older isotty is replaced at the next `isotty up`
    in a project, or at once with `isotty daemon restart`.
  EOS
''',
    },
    'opeco': {
        'repo': 'yacchin1205/opeco-link',
        'asset': 'opeco_{version}_darwin_{arch}.tar.gz',
        'url': 'opeco_#{version}_darwin_#{arch}.tar.gz',
        'binary': '"opeco"',
        'desc': 'Follow and answer an agent or CLI session from your devices, end-to-end encrypted',
        'caveats': '',
    },
}


def get(url, **headers):
    req = urllib.request.Request(url, headers={'Accept': 'application/vnd.github+json', 'User-Agent': 'homebrew-tap-update', **headers})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def cask(name, project):
    repo = project['repo']
    release = json.loads(get(f'https://api.github.com/repos/{repo}/releases/latest', Authorization='Bearer ' + os.environ['GITHUB_TOKEN']))
    version = release['tag_name'].removeprefix('v')
    sums = {}
    for line in get(f'https://github.com/{repo}/releases/download/v{version}/checksums.txt').decode().splitlines():
        digest, _, asset = line.partition('  ')
        sums[asset.strip()] = digest
    found = {}
    for arch in ('arm64', 'amd64'):
        asset = project['asset'].format(version=version, arch=arch)
        if asset not in sums:
            sys.exit(f'{asset} is not in the checksums of {repo} v{version}')
        found[arch] = sums[asset]
    text = f'''cask "{name}" do
  arch arm: "arm64", intel: "amd64"

  version "{version}"
  sha256 arm:   "{found['arm64']}",
         intel: "{found['amd64']}"

  url "https://github.com/{repo}/releases/download/v#{{version}}/{project['url']}"
  name "{name}"
  desc "{project['desc']}"
  homepage "https://github.com/{repo}"

  binary {project['binary']}

{QUARANTINE}{project['caveats']}end
'''
    return version, text


def main():
    CASKS.mkdir(exist_ok=True)
    changed = []
    for name, project in PROJECTS.items():
        version, text = cask(name, project)
        path = CASKS / f'{name}.rb'
        if not path.exists() or path.read_text() != text:
            path.write_text(text)
            changed.append(f'{name} {version}')
    print(', '.join(changed))


if __name__ == '__main__':
    main()
