class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.80.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/af9b56f8-54c0-4877-ba76-f443e5fd5145/darwin-arm64.gz"
      sha256 "0b75adfad160e6b61d5fa8cd4b47777e9e7a29226b01b95aecde0e23ed8cad8f"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/af9b56f8-54c0-4877-ba76-f443e5fd5145/darwin-x64.gz"
      sha256 "2416b5cd6f676cd5376d985a9741cbe704d04f8b5d00825b4526cb7040ae505d"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/af9b56f8-54c0-4877-ba76-f443e5fd5145/linux-arm64.gz"
      sha256 "0d56e96be78283ada6481df8a73bcb352419b54c30765b00051bee0f002cdc39"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/af9b56f8-54c0-4877-ba76-f443e5fd5145/linux-x64.gz"
      sha256 "57de6d0698b5a66a9dff10a3a7f750492bb4f2d204277f60b49ffad75867ed2e"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/af9b56f8-54c0-4877-ba76-f443e5fd5145/darwin-arm64?kind=photon-wasm"
    sha256 "10468181565c56004c867f3a4af96f89a0ef5a63a72f2b5fb12c1f1992a3615c"
  end

  def install
    libexec.install Dir["*"].first => "raft-computer"
    chmod 0755, libexec/"raft-computer"
    resource("photon-wasm").stage { libexec.install Dir["*"].first => "photon_rs_bg.wasm" }
    (bin/"raft-computer").write <<~SH
      #!/bin/sh
      if [ "${1:-}" = "upgrade" ]; then
        case "${2:-}" in
          -h|--help) ;;
          *)
            echo "raft-computer was installed via Homebrew. Upgrade it with:" >&2
            echo "  brew upgrade alexkuang0/tap/raft-computer" >&2
            echo "If the background service is running, restart it afterwards:" >&2
            echo "  raft-computer restart" >&2
            exit 1
            ;;
        esac
      fi
      exec "#{libexec}/raft-computer" "$@"
    SH
    chmod 0755, bin/"raft-computer"
  end

  def caveats
    <<~EOS
      Connect this machine to a Raft server (opens a browser to approve it):
        raft-computer setup /<server>

      Update with `brew upgrade raft-computer`, then run `raft-computer restart`
      if the service is running. Running `raft-computer upgrade` prints these
      instructions instead of self-updating.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/raft-computer --version").strip
    assert_match "brew upgrade", shell_output("#{bin}/raft-computer upgrade 2>&1", 1)
  end
end
