class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.67.0"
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
      url "https://hands.build/dl/raft-computer-cli/releases/180d537c-b051-4886-86f3-04e4fe8b4136/darwin-arm64.gz"
      sha256 "698617c1400b379427fd47388b9829d1e4dac711881683c261483b5ce95e7736"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/180d537c-b051-4886-86f3-04e4fe8b4136/darwin-x64.gz"
      sha256 "d860f049a040bb15e8fb4992baa15773663b5dc759dbb907bfdbab6abba8e126"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/180d537c-b051-4886-86f3-04e4fe8b4136/linux-arm64.gz"
      sha256 "4f015f48427306655701d5965082f7c0d53bb95e935470897c10a68f78b7dd96"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/180d537c-b051-4886-86f3-04e4fe8b4136/linux-x64.gz"
      sha256 "31428591ca4804b5f8f5e3abe5f322de43da4f09d2f424056d68b2ce9290bbf1"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/180d537c-b051-4886-86f3-04e4fe8b4136/darwin-arm64?kind=photon-wasm"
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
