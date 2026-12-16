cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.11"
  sha256 arm:   "f4d81355d567528bd22c5f94ad6f5c71d038700c67205c707ab515b35b05dec9",
         intel: "33efe4e776eed67d11abdceb0932acd528e8217c48ac2ed859e3e35ec86bdede"

  url "https://github.com/yacchin1205/isotty/releases/download/v#{version}/isotty_#{version}_darwin_#{arch}"
  name "isotty"
  desc "Keep risky tasks and coding agents in a disposable isolated environment"
  homepage "https://github.com/yacchin1205/isotty"

  binary "isotty_#{version}_darwin_#{arch}", target: "isotty"

  # The release binaries are not signed, and macOS refuses to run one that
  # carries the quarantine brew may set on a download. xattr -c clears the
  # attributes and, unlike -d, succeeds on a file that has none.
  postflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-cr", "{{staged_path}}"]
    end
  end

  caveats <<~EOS
    A daemon started by an older isotty is replaced at the next `isotty up`
    in a project, or at once with `isotty daemon restart`.
  EOS
end
