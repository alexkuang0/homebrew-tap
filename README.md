# Homebrew Tap

Third-party Homebrew tap. Casks live in `Casks/`, formulae in `Formula/`.

## Install

```bash
brew tap alexkuang0/tap
brew trust alexkuang0/tap
brew install --cask ego-lite
```

## Casks

### ego-lite

[ego lite](https://lite.ego.app/) is a Chromium browser for running AI-agent web automation in isolated Spaces. macOS only (Apple Silicon and Intel). Windows and Linux are not shipped yet.

```bash
brew install --cask alexkuang0/tap/ego-lite
```

The cask also links `ego-browser` onto your PATH from inside the app bundle.

### waku

[Waku](https://waku.sh/) is a native desktop app for working with local coding agents. macOS only (Apple Silicon, Ventura or newer).

```bash
brew install --cask alexkuang0/tap/waku
```

### yab

[Yab](https://yetanotherbrowser.com/) is a WebKit browser built on Arc's ideas, where your own Claude or ChatGPT works in your tabs. macOS only (Apple Silicon and Intel, Sequoia or newer).

```bash
brew install --cask alexkuang0/tap/yab
```

### paradev

[Paradev](https://paradev.com/) (formerly Superset) is a workspace for running coding agents in parallel. macOS Ventura or newer (Apple Silicon and Intel).

```bash
brew install --cask alexkuang0/tap/paradev
```

The app bundle is still named `Superset.app`; macOS displays it as Paradev.

### tailremote

[TailRemote](https://tailremote.com/) is an open-source peer-to-peer WebRTC remote desktop host for streaming a Mac to any browser over Tailscale or LAN. macOS Ventura or newer (Apple Silicon only).

```bash
brew install --cask alexkuang0/tap/tailremote
```

The cask also links the `tailremote` CLI onto your PATH from inside the app bundle.

### font-openmono

[OpenMono](https://openmono.com/) is Anomaly's monospace font family for code and terminals (Anomaly also makes OpenCode). 90 styles: 9 weights × 5 widths, upright and italic, with code ligatures. SIL OFL 1.1.

```bash
brew install --cask alexkuang0/tap/font-openmono
```

### font-openmono-nerd

OpenMono with Nerd Fonts icons, for terminals. Every character is one cell wide, so columns stay lined up, and it adds the symbols OpenCode's terminal interface draws. 4 styles: Regular, Bold, Italic, Bold Italic. Family name `OpenMono Nerd`.

```bash
brew install --cask alexkuang0/tap/font-openmono-nerd
```

### font-openmono-kinky

OpenMono with eleven alternate letter shapes as the defaults: slashed zero, single-storey a, double-storey g, cursive k and so on. 90 styles, and a separate family name (`OpenMono Kinky`), so it installs next to OpenMono.

```bash
brew install --cask alexkuang0/tap/font-openmono-kinky
```

Use `OpenMono` in editors and `OpenMono Nerd` in terminals. Code ligatures are on by default; turn them off with `font-feature = -calt` (Ghostty), `disable_ligatures always` (kitty) or `"editor.fontLigatures": false` (VS Code).

## Formulae

### raft-computer

[Raft Computer](https://raft.build/) is the CLI that connects a machine to a Raft server so its agents can run there. macOS and Linux (arm64 and x64).

```bash
brew install alexkuang0/tap/raft-computer
raft-computer setup /my-server
```

Update it with `brew upgrade raft-computer` (then `raft-computer restart` if the service is running). Running `raft-computer upgrade` prints these instructions instead of self-updating. `brew uninstall` leaves `~/.raft` in place.

## Update / uninstall

The apps self-update. `brew upgrade` is a no-op unless you pass `--greedy`. The OpenMono casks are version- and checksum-pinned, so a plain upgrade picks up new releases.

```bash
brew upgrade --cask --greedy ego-lite waku yab paradev tailremote
brew upgrade --cask font-openmono font-openmono-nerd font-openmono-kinky
brew uninstall --cask ego-lite waku yab paradev tailremote font-openmono font-openmono-nerd font-openmono-kinky
brew uninstall --cask --zap ego-lite waku yab paradev tailremote
```
