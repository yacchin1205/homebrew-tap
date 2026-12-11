#!/usr/bin/env python3
"""Write Casks/isotty.rb for isotty's latest release on GitHub.

The release's checksums.txt gives the sha256 of each Mac binary. Run by the
update workflow; it needs no credential, as the release is public.
"""
import json
import pathlib
import sys
import urllib.request

REPO = 'yacchin1205/isotty'
CASK = pathlib.Path(__file__).resolve().parent.parent / 'Casks' / 'isotty.rb'

TEMPLATE = '''cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "{version}"
  sha256 arm:   "{arm64}",
         intel: "{amd64}"

  url "https://github.com/{repo}/releases/download/v#{{version}}/isotty_#{{version}}_darwin_#{{arch}}"
  name "isotty"
  desc "Keep risky tasks and coding agents in a disposable isolated environment"
  homepage "https://github.com/{repo}"

  binary "isotty_#{{version}}_darwin_#{{arch}}", target: "isotty"

  # The release binaries are not signed, and macOS refuses to run one that
  # carries the quarantine brew may set on a download. A download brew did
  # not quarantine has none to remove, hence must_succeed: false.
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-d", "com.apple.quarantine", "#{{staged_path}}/isotty_#{{version}}_darwin_#{{arch}}"],
                   must_succeed: false
  end

  caveats <<~EOS
    A daemon started by an older isotty is replaced at the next `isotty up`
    in a project, or at once with `isotty daemon restart`.
  EOS
end
'''


def get(url):
    req = urllib.request.Request(url, headers={'Accept': 'application/vnd.github+json', 'User-Agent': 'homebrew-tap-update'})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def main():
    release = json.loads(get(f'https://api.github.com/repos/{REPO}/releases/latest'))
    version = release['tag_name'].removeprefix('v')
    checksums = get(f'https://github.com/{REPO}/releases/download/v{version}/checksums.txt').decode()
    sums = {}
    for line in checksums.splitlines():
        digest, _, name = line.partition('  ')
        sums[name.strip()] = digest
    found = {}
    for arch in ('arm64', 'amd64'):
        name = f'isotty_{version}_darwin_{arch}'
        if name not in sums:
            sys.exit(f'{name} is not in the checksums of v{version}')
        found[arch] = sums[name]
    CASK.parent.mkdir(exist_ok=True)
    CASK.write_text(TEMPLATE.format(version=version, repo=REPO, **found))
    print(f'isotty {version}')


if __name__ == '__main__':
    main()
