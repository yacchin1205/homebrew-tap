cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2027.1.1"
  sha256 arm:   "722406646206a0e8ed6cee2a2ce8dbdca0f0504b93fd39e70b59a9ac789ab627",
         intel: "18ece7af20a893d302989af824c88f332fff150e3df38f475aabd98497b21ff5"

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
