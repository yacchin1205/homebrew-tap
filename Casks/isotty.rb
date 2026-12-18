cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.14"
  sha256 arm:   "5cfe418084f76c543d38ce27ebb6d0cc25ab3a243e670b8a88a96e14840dc0f4",
         intel: "ed4fc4c6f3c59180d1290189167f25ab01ef94a4910f76d41f15f11a14bfb854"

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
