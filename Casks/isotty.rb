cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.6"
  sha256 arm:   "b73d45d0e7c05fb66e7e24ab4cb2d012f09c8059648b9a483bec347f5d5a947a",
         intel: "c1c32be823346ae6c89014c95369765e9752f380f4b76323d610bbe6c81008be"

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
