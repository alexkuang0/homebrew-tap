class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.65.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/b8cd063e-ed4b-4693-a41b-c0371dd8e7a0/darwin-arm64.gz"
      sha256 "2a8554e41c6eff5e4150b964cc5be8d7a6c261f12748f5dde11004e95e9d94b6"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/b8cd063e-ed4b-4693-a41b-c0371dd8e7a0/darwin-x64.gz"
      sha256 "04369605342c25eccfea1b2efb3b9b2b4436f5a208deb8cc86b054d3e36a6322"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/b8cd063e-ed4b-4693-a41b-c0371dd8e7a0/linux-arm64.gz"
      sha256 "f4ed4c59520c808e898bbf104ac7797c0d3b1ceb5f2cb8107edd1b532062711c"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/b8cd063e-ed4b-4693-a41b-c0371dd8e7a0/linux-x64.gz"
      sha256 "534ed32cf4eacdef6ea3faa77f4d9e32a2d008555a491df014f24bbc9cb8e6fa"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/b8cd063e-ed4b-4693-a41b-c0371dd8e7a0/darwin-arm64?kind=photon-wasm"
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
