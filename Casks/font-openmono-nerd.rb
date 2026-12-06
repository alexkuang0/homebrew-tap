cask "font-openmono-nerd" do
  version "1.001"
  sha256 "1ce41fc09ec180244ecc1c15d01da2b755fe49128c47964b8a23e7631dc0e667"

  url "https://github.com/anomalyco/openmono/releases/download/v#{version}/OpenMonoNerd-#{version}.zip"
  name "OpenMono Nerd"
  desc "OpenMono with Nerd Fonts icons, one cell wide, for terminals"
  homepage "https://openmono.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The zip nests the fonts in a versioned folder; flatten it so bumps only touch version/sha256.
  rename "OpenMonoNerd-*/ttf", "ttf"

  font "ttf/OpenMonoNerd-Bold.ttf"
  font "ttf/OpenMonoNerd-BoldItalic.ttf"
  font "ttf/OpenMonoNerd-Italic.ttf"
  font "ttf/OpenMonoNerd-Regular.ttf"
end
