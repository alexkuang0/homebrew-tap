cask "paradev" do
  arch arm: "arm64", intel: "x64"

  version "2.2.0"
  sha256 arm:   "fe4acb5be6e3c05d0331d3205a177af45aef59b7efbfdd66c7fce92536a446db",
         intel: "cff861af5ab344ed9117012c8d98f46852e8c023227858d2b202e640047db7a9"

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
