cask "paradev" do
  arch arm: "arm64", intel: "x64"

  version "2.0.16"
  sha256 arm:   "78dd0b537f402cf341e2203c22d13a5ea3982f5a9320893157f654a9f79971cc",
         intel: "a5146b0d60f2e1eb6730b9dcdb216df84954502225b4e6926781d517de255abb"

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
