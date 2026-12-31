cask "isotty" do
  arch arm: "arm64", intel: "amd64"

  version "2026.12.19"
  sha256 arm:   "f3aaddd169386021863b4a1b6c5b1a17dee24b3e17547bfe1f4cc9f94332ff58",
         intel: "dc2e2248de302eb4bced3a166f7347bb905eb9cfbdb6c5205d571983e0c262c0"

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
