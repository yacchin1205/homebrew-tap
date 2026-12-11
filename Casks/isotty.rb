cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.3"
  sha256 arm:   "0d6fae0f2835b91584f1d88f1faedec1db5cb278174859b71f4b2f0538ee9598",
         intel: "7c9b6f1d88fc518d0bc780ab710a6f7741811ce5681ab09dfa9fd247ae4f372f"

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
