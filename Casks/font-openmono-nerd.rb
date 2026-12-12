cask "font-openmono-nerd" do
  version "1.002"
  sha256 "77ecbe3fa29248543b679f8a9dbb16707074343dfe06fb42bd233fb5d11549ea"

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
