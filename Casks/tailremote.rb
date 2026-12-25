cask "tailremote" do
  version "2.4.0"
  sha256 "cdb451530676cd4165689255e458a2f9115ac8e3b100227eefc77e3224fec451"

  url "https://github.com/LewisOrton/tailremote/releases/download/v#{version}/TailRemote-#{version}-arm64.dmg"
  name "TailRemote"
  desc "Peer-to-peer WebRTC remote desktop host over Tailscale and LAN"
  homepage "https://tailremote.com/"

  livecheck do
    url "https://updates.tailremote.com/latest.json"
    regex(/"version"\s*:\s*"(\d+(?:\.\d+)+)"/i)
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "TailRemote.app"
  binary "#{appdir}/TailRemote.app/Contents/MacOS/TailRemote", target: "tailremote"

  uninstall launchctl: "com.reddawn.tailremote.daemon",
            quit:      "com.reddawn.tailremote"

  zap trash: [
    "~/Library/Application Support/TailRemote",
    "~/Library/HTTPStorages/com.reddawn.tailremote",
    "~/Library/Preferences/com.reddawn.tailremote.plist",
  ]
end
