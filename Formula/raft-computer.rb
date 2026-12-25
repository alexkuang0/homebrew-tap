class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.81.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/152b3b3a-72d1-488b-83fc-c9d05fc2ee04/darwin-arm64.gz"
      sha256 "1ad9586eb88ac39421b741a051059d73beafd33f1a1cb0e945a3a8f735df22c9"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/152b3b3a-72d1-488b-83fc-c9d05fc2ee04/darwin-x64.gz"
      sha256 "e26617c71474390c166c9e60daae0b4b57e152ffb943d78ea783c8cfb7400c3a"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/152b3b3a-72d1-488b-83fc-c9d05fc2ee04/linux-arm64.gz"
      sha256 "c08332178e2ec8b5f91aa99d97f66cb9e59bd77517e762293ecbb62b0f9916df"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/152b3b3a-72d1-488b-83fc-c9d05fc2ee04/linux-x64.gz"
      sha256 "4aa9296a544b19e98b54573fc9849fc32da1c6aa65a8f909878e4543c9304cdd"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/152b3b3a-72d1-488b-83fc-c9d05fc2ee04/darwin-arm64?kind=photon-wasm"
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
