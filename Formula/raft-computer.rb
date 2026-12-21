class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.77.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/1dec9d92-b172-43e7-b3f0-ef441d81a65a/darwin-arm64.gz"
      sha256 "6edf14fd38ca0595dca1c6a6d68c22d0b027870ad8bae5c3ce6f938aca2f8861"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/1dec9d92-b172-43e7-b3f0-ef441d81a65a/darwin-x64.gz"
      sha256 "ebeb40cd5787032f5ed4af30efb2c1460133a65248c5233912f2dd860fc52fe6"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/1dec9d92-b172-43e7-b3f0-ef441d81a65a/linux-arm64.gz"
      sha256 "1d4701dc2d4a521f9878d12419d4d903ab79da73a0c7ee47a02d32e52672a9ce"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/1dec9d92-b172-43e7-b3f0-ef441d81a65a/linux-x64.gz"
      sha256 "c5cfc001fd73fd218db4c1e9e564c16ee1110204345bd58682982fcb460a001b"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/1dec9d92-b172-43e7-b3f0-ef441d81a65a/darwin-arm64?kind=photon-wasm"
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
