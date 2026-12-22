cask "paradev" do
  arch arm: "arm64", intel: "x64"

  version "2.0.22"
  sha256 arm:   "473610d5b07a4fb1ba78f5325736227515e3967761e8ced5979b2f9ac0876d75",
         intel: "c5a66b3ccba22da2ace280ad2748e4a8be055bc1188be28b2aaf0bccce55e944"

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
