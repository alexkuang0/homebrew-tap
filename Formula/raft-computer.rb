class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.53.0"
  license :cannot_represent

  LIVECHECK_URL = "https://hands.build/public/v2/apps/raft-computer-cli/updates/check?product_type=cli-binary&current_version=0.0.0&current_version_code=0&platform=darwin&arch=arm64&channel=main".freeze

  livecheck do
    url LIVECHECK_URL
    strategy :json do |json|
      json.dig("release", "version")
    end
  end

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/d675cecf-9ed8-44a8-85bc-d3f13b5e7926/darwin-arm64.gz"
      sha256 "49ae4fbc8ace43408c09a97729ae16089c5c360e7a6534105bc85fe04c38f703"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/d675cecf-9ed8-44a8-85bc-d3f13b5e7926/darwin-x64.gz"
      sha256 "a8f44680e48e2b57776f00b0b0a748bff4b8d9035998bb6237b724eca5c82b0a"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/d675cecf-9ed8-44a8-85bc-d3f13b5e7926/linux-arm64.gz"
      sha256 "840a6b20afa018193b8ed71cf2639cbcccad3e2a1e199419a5ed8c06f479b2ec"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/d675cecf-9ed8-44a8-85bc-d3f13b5e7926/linux-x64.gz"
      sha256 "26e08c4f8cdbcc3af49fe3255534272d6d6c140952e7043e663a06f3e214f7b1"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/d675cecf-9ed8-44a8-85bc-d3f13b5e7926/darwin-arm64?kind=photon-wasm"
    sha256 "10468181565c56004c867f3a4af96f89a0ef5a63a72f2b5fb12c1f1992a3615c"
  end

  def install
    libexec.install Dir["*"].first => "raft-computer"
    chmod 0755, libexec/"raft-computer"
    resource("photon-wasm").stage { libexec.install Dir["*"].first => "photon_rs_bg.wasm" }
    bin.install_symlink libexec/"raft-computer"
  end

  def caveats
    <<~EOS
      Connect this machine to a Raft server (opens a browser to approve it):
        raft-computer setup /<server>

      Update with `brew upgrade raft-computer`, then run `raft-computer restart`
      if the service is running. `raft-computer upgrade` does not work for
      Homebrew installs: it refuses and changes nothing.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/raft-computer --version").strip
  end
end
