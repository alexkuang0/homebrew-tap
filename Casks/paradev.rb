cask "paradev" do
  arch arm: "arm64", intel: "x64"

  version "2.0.11"
  sha256 arm:   "1a24832fb56575552291ffb960455f8d00a77b0a33b5abc8f95753307a578d42",
         intel: "932460324a78c2c299cd74bd7bc96fbf80715497cfeff732a2996b3537f862c2"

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
