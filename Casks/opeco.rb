cask "opeco" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.0"
  sha256 arm:   "25fcc87181fbd17838a11dfd3094433722713dbed3a41d79bf4aa19af6fa3cf0",
         intel: "5d9a09a4c8c606b86f3b532f68bc82fa79b85651bace57f13ff6bc15588cbcbe"

  url "https://github.com/yacchin1205/opeco-link/releases/download/v#{version}/opeco_#{version}_darwin_#{arch}.tar.gz"
  name "opeco"
  desc "Follow and answer an agent or CLI session from your devices, end-to-end encrypted"
  homepage "https://github.com/yacchin1205/opeco-link"

  binary "opeco"

  # The release binaries are not signed, and macOS refuses to run one that
  # carries the quarantine brew may set on a download. xattr -c clears the
  # attributes and, unlike -d, succeeds on a file that has none.
  postflight_steps do
    on_macos do
      run "/usr/bin/xattr", args: ["-cr", "{{staged_path}}"]
    end
  end
end
