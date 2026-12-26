cask "opeco" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.3"
  sha256 arm:   "79f3decb501050bb7a23ce7301a498fea6cffc05a7fcdd1af3be6326984a7f0f",
         intel: "ab9ca118160caa23f37a29da1c7340a82a871b8582d102614d7e664c24135b8c"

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
