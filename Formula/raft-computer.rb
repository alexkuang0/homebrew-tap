class RaftComputer < Formula
  desc "Connect this machine to Raft so agents can run here"
  homepage "https://raft.build/"
  version "1.84.2"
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
      url "https://hands.build/dl/raft-computer-cli/releases/725c97f6-dd1d-4c55-ad7f-406ae0e9bd95/darwin-arm64.gz"
      sha256 "cb1c9ff0faff0aef0ad233be0d5bb4f590ccf7ee77cd93029d9b011e44b3090c"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/725c97f6-dd1d-4c55-ad7f-406ae0e9bd95/darwin-x64.gz"
      sha256 "4d680972bfc1f8d395caa57ad1bbb93dbb2c9ea008db0bf8b46390e981226190"
    end
  end

  on_linux do
    on_arm do
      url "https://hands.build/dl/raft-computer-cli/releases/725c97f6-dd1d-4c55-ad7f-406ae0e9bd95/linux-arm64.gz"
      sha256 "2fea86ac18353c1bf6e31e0a3d6357c240d749e15e8ad4cba09801f691c7d610"
    end
    on_intel do
      url "https://hands.build/dl/raft-computer-cli/releases/725c97f6-dd1d-4c55-ad7f-406ae0e9bd95/linux-x64.gz"
      sha256 "b5681bb1cc234f9f76eb7b7f79e263036f75143c8f3322c6132ed1ab5f78ab8c"
    end
  end

  resource "photon-wasm" do
    url "https://hands.build/dl/raft-computer-cli/releases/725c97f6-dd1d-4c55-ad7f-406ae0e9bd95/darwin-arm64?kind=photon-wasm"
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
