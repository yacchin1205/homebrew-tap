cask "opeco" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.2"
  sha256 arm:   "33388ede6c4ca9183dc315377c45549940d0aeadb3e682835881dcfca86e8a98",
         intel: "834c15dc1ef6447c5902f96d494611b31820d826d5caa764b377332d4281c734"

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
