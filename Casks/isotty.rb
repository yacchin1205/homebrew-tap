cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.12"
  sha256 arm:   "8f7db9a6fb6b07ede38f521eb8a899756ff47cf3a7d7834e698d41271f8e8d0d",
         intel: "1f783ed3f62a6969068ac3cc2e616f535a4154c8a620661b4747e6960dbdd10e"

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
