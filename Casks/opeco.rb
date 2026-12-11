cask "opeco" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.1"
  sha256 arm:   "cb28bef9aa6451a08709f622da55b797a757efa130b9b8d99046bca45aee3627",
         intel: "17717290af1b460d9bee7bd03afd06f58eb4f8d9a3caa2c4814bc04cdfa51353"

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
