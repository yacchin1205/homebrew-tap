cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.2"
  sha256 arm:   "22ba334cf257547fafe6a1eb474c9c4442ac4382d56ba9dc6abdf179ff460bf8",
         intel: "eb37502cf24aaee80b98494d55c05b6642d0cb11d2da7dc034a9149ba7a418ea"

  url "https://github.com/yacchin1205/isotty/releases/download/v#{version}/isotty_#{version}_darwin_#{arch}"
  name "isotty"
  desc "Keep risky tasks and coding agents in a disposable isolated environment"
  homepage "https://github.com/yacchin1205/isotty"

  binary "isotty_#{version}_darwin_#{arch}", target: "isotty"

  # The release binaries are not signed, and macOS refuses to run one that
  # carries the quarantine brew may set on a download. A download brew did
  # not quarantine has none to remove, hence must_succeed: false.
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-d", "com.apple.quarantine", "#{staged_path}/isotty_#{version}_darwin_#{arch}"],
                   must_succeed: false
  end

  caveats <<~EOS
    A daemon started by an older isotty is replaced at the next `isotty up`
    in a project, or at once with `isotty daemon restart`.
  EOS
end
