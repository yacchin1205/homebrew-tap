cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.16"
  sha256 arm:   "fd1868f978de103d29e45f4c3cae7209ff255c663634aab7a3afa6bcdcdca906",
         intel: "afd2b58a5f3de538646c290a25c6bdb606a147ed507033a2888ad1c86e67f2b5"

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
