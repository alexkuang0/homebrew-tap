cask "paradev" do
  arch arm: "arm64", intel: "x64"

  version "2.0.13"
  sha256 arm:   "7236894906a094830bc2b5ec725ed365ccecd41a0ef4527a3bd123e9a45777ad",
         intel: "ce8630ba4c99c998101b4000bba70210c2785067df3954f983caee8d5da47fcc"

  url "https://github.com/ParadevAI/Paradev/releases/download/desktop-v#{version}/Paradev-#{version}-#{arch}.dmg",
      verified: "github.com/ParadevAI/Paradev/"
  name "Paradev"
  name "Superset"
  desc "Workspace for running coding agents in parallel"
  homepage "https://paradev.com/"

  livecheck do
    url "https://github.com/ParadevAI/Paradev/releases/latest/download/latest-mac.yml"
    strategy :electron_builder
  end

  auto_updates true
  depends_on macos: :ventura

  app "Superset.app"

  uninstall quit: "com.superset.desktop"

  zap trash: [
    "~/Library/Application Support/Superset",
    "~/Library/Caches/com.superset.desktop",
    "~/Library/Caches/com.superset.desktop.ShipIt",
    "~/Library/Logs/Superset",
    "~/Library/Preferences/com.superset.desktop.plist",
    "~/Library/Saved Application State/com.superset.desktop.savedState",
  ]
end
