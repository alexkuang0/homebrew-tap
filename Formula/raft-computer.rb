class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.61.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/316c35b3-424e-4a5f-97a8-f9e4bc13c4ce/darwin-arm64.gz"
      sha256 "d85c271ee2f611d98e77442809282c9f7489ed3e5edefafb71b92831f29e8808"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/316c35b3-424e-4a5f-97a8-f9e4bc13c4ce/darwin-x64.gz"
      sha256 "7cb98a679a53cc6d9d8d6190c1cf69157d412bba3c083eb7b859ec99ee04bcfe"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/316c35b3-424e-4a5f-97a8-f9e4bc13c4ce/linux-arm64.gz"
      sha256 "c25011016bc450343cc3e9cf6e8315e67cef019b8ba2428466a2a51aac6b3bac"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/316c35b3-424e-4a5f-97a8-f9e4bc13c4ce/linux-x64.gz"
      sha256 "14a59f2d30d6ae7b313c9d70385c9d2a4d0381f12bbfd2a66a5b49452f25c2cc"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/316c35b3-424e-4a5f-97a8-f9e4bc13c4ce/darwin-arm64?kind=photon-wasm"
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
