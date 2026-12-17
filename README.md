# dotfiles

Personal development environment configuration for **Ubuntu/Regolith** and **macOS**.

## What's included

### Shell (Zsh + Oh My Zsh)
- Starship prompt with custom config
- Plugins: git, docker, fzf, fzf-tab, z, zsh-autosuggestions, zsh-syntax-highlighting, zsh-autopair
- Modern CLI aliases: `bat`, `eza`, `zoxide`, `fd`, `ripgrep`
- Local overrides via `~/.zsh.local`

### Git
- Rebase on pull, auto-setup remote, prune on fetch
- Delta as pager (side-by-side diffs with syntax highlighting)
- 20+ useful aliases
- zdiff3 conflict style, rerere enabled
- Local overrides via `~/.gitconfig.local`

### Terminal
- **Alacritty** with Dracula theme (Linux only; the macOS cask fails Gatekeeper)
- **Tmux** with sane defaults (Ctrl-A prefix, mouse, splits with `|` and `-`)

### Editors
- **VS Code** settings and extensions list with install script
- **Claude Code** plugin configuration
- **.editorconfig** for cross-editor consistency

### AeroSpace (macOS only)
- Tiling window manager config (i3-like), running the [AeroSpace-edge](https://github.com/vitorebatista/AeroSpace-edge) fork (`brew install --cask vitorebatista/tap/aerospace-edge`; app `AeroSpace-edge.app`, CLI `aerospace-edge`, socket `/tmp/vitorebatista.aerospace-edge-$USER.sock`)
- Window rules match by `app-name-regex-substring` (Slack → S, VS Code → C, Chrome → 9, Brave → 1, WhatsApp → W, Spotify/Music → M; Finder/QuickTime float)
- JankyBorders on startup; SketchyBar updates are fully event-driven (no exec callbacks in the config)
- **`alt-\`` / `alt-shift-\`` cycle windows within the focused workspace** (`bin/aerospace-cycle`). Cmd+Tab only reaches apps, so it never finds a second window of the same app, and `focus dfs-next` ignores `--boundaries workspace` and walks onto other workspaces.
- **App self-activation is bounced** (`bin/aerospace-focus-guard`, on `exec-on-workspace-change`). WhatsApp on a new message — Electron apps generally — raises itself and AeroSpace follows, yanking the desktop mid-sentence. `focus-follows-app-activation = 'smart'` relayouts wrongly here, so the guard judges it externally: a switch is user-driven when the last HID input is under 2s old, and anything older gets sent back. **Tradeoff:** an app that takes longer than that to open its first window after you click gets bounced too — widen `GRACE` in the script if it bites. Set `exec-on-workspace-change = []` to turn it off.
- **Homebrew must come first on `PATH`.** A hand-downloaded `aerospace` in `/usr/local/bin` shadowed the Homebrew one for months; the older CLI cannot speak the running fork's socket protocol, so every query died as `Socket is not connected` while the app itself was fine.

### SketchyBar (macOS only)
Lua (SbarLua) status bar based on [bin101's config](https://github.com/bin101/dotfiles), floating-bar style (rounded, translucent, 8px margins).

- **Event-driven AeroSpace integration** — a C provider subscribes to the AeroSpace socket (needs the fork's socket-protocol handshake, fork.8+); workspace/focus/mode/window events stream straight into the bar
- **Workspace profiles** — profiles are named groups of workspaces (`Personal`, `Work`). The bar shows only the active profile's workspaces; focusing a workspace switches to the profile that owns it; an unassigned workspace is adopted by the active profile when it gets its first window. Managed from the 󰕰 dropdown (create/rename/delete); state in `~/.local/state/aerospace/workspace_profiles.json`
- **Per-workspace pills** with app icons (empty workspaces hidden unless focused), binding-mode indicator, front app
- **Right side:** clock (click → Calendar), next-meeting countdown via icalBuddy (`Xmin left · title`, filtered to the work calendar), network up/down with details popup, CPU % + memory % (colored by load, click → Stats), Secure Input padlock warning
- Battery and Low Power Mode widgets exist but are commented out in `items/widgets/init.lua`
- **Keep the item count low.** Every bar item is a window macOS rebuilds when displays sleep/wake, so a heavy bar goes unresponsive for up to a minute after unlocking. Measured on this setup (3 displays): 148 items → 30–95s stall; 55 items → none. A 3-item probe bar with identical geometry never stalled, which is how the item count was identified as the axis. Workspace items are therefore created **on demand** (a workspace gets a pill/bracket/padding only while it has windows or is focused) instead of creating all 33 and hiding them.
- **Never let an AeroSpace query raise.** While the screen is locked there is no focused window, so `aerospace` exits 2; an uncaught error kills the sketchybar config process, which is respawned and rebuilds every item — looking exactly like the bar restarting. `aeroLua.lua` degrades failures to empty results in `passthrough()`/`workspace()`.
- Items stay `updates = "when_shown"` on purpose: updating while the bar is hidden only queues work that floods in at unlock.
- Fonts: Hack Nerd Font (SF Pro variant available by flipping `settings.lua` + `helpers/default_font.lua`)
- Deps are installed by `setup/install-macos.sh` (step 4): lua, luarocks, ical-buddy, fastfetch, sketchybar, borders, sketchybar-app-font, SbarLua, luasocket/dkjson. Grant sketchybar **Calendars** access (for the meeting item) and AeroSpace **Accessibility**; screenshots need AeroSpace to have **Screen Recording**

### fastfetch
- Apple-logo system info preset (`apple.jsonc`)

### Screenshots & trackpad (macOS only)
- **macOS `screencapture`** bound to `alt-shift-s` in AeroSpace (`-i -c`: drag a region, lands on the clipboard)
- **aerospace-swipe** (`aerospace-swipe/`) — three-finger workspace switching; the installer patches out upstream's `signal(SIGCHLD, SIG_IGN)`, which breaks its CLI fallback, and installs the launch agent with a working `PATH`
- **`wake-rearm.patch`** — upstream re-enables its gesture tap when macOS disables it, but only from inside the tap callback, so it needs an event to still arrive. Sleep can tear the tap down and deliver nothing: swipes go dead while the process stays healthy and `KeepAlive` sees nothing wrong. The patch re-checks the tap on `NSWorkspaceDidWakeNotification` and re-enables or rebuilds it. Rebuilding the app invalidates its ad-hoc signature, so macOS asks for **Accessibility** again.

### After a fresh install — permissions macOS will ask for
`setup/install-macos.sh` installs and links everything, but these grants are manual:
**Accessibility** for AeroSpace and AerospaceSwipe, **Screen Recording** for AeroSpace (it spawns `screencapture`), **Calendars** for sketchybar (the next-meeting item), and temporarily **Full Disk Access** for your terminal so step 8 can exclude `~/Work` from Spotlight (revoke it afterwards; the exclusion stays). AeroSpace fork builds are ad-hoc signed, so its Accessibility grant must be re-approved after every upgrade.

### Regolith (Linux only)
- i3xrocks bar: CPU%, Memory%, Disk%, Temperature, Battery, Time
- Xresources overrides
- auto-cpufreq for CPU governor management
- Swap tuning (8GB, swappiness=10)

### Tools installed
| Tool | Purpose |
|------|---------|
| bat | cat with syntax highlighting |
| eza | ls with icons and git status |
| fd | find alternative |
| fzf | fuzzy finder |
| ripgrep | fast grep |
| zoxide | smart cd |
| git-delta | beautiful diffs |
| tmux | terminal multiplexer |
| ncdu | disk usage analyzer |
| alacritty | GPU-accelerated terminal (Linux only) |

## Quick start

### Ubuntu / Regolith
```bash
git clone https://github.com/vitorebatista/dotfiles ~/dotfiles
bash ~/dotfiles/setup/install-ubuntu.sh
```

### macOS
```bash
git clone https://github.com/vitorebatista/dotfiles ~/dotfiles
bash ~/dotfiles/setup/install-macos.sh
```

### Symlinks only (tools already installed)
```bash
bash ~/dotfiles/setup/symlinks.sh
```

## Day-to-day usage

### Sync local changes back to repo
```bash
dotfiles-sync
```
Copies current configs into the repo and shows what changed.

### Update dotfiles from repo on another machine
```bash
dotfiles-update
```
Pulls latest changes, re-applies symlinks, and updates zsh plugins.

## Structure

```
dotfiles/
├── zsh/                  # Zsh configuration
│   └── .zshrc
├── git/                  # Git configuration
│   └── .gitconfig
├── starship/             # Starship prompt theme
│   └── starship.toml
├── alacritty/            # Alacritty terminal config
│   └── alacritty.toml
├── tmux/                 # Tmux config
│   └── .tmux.conf
├── vscode/               # VS Code
│   ├── settings.json
│   ├── extensions.txt
│   └── install-extensions.sh
├── claude/               # Claude Code
│   └── settings.json
├── regolith/             # Regolith desktop (Linux)
│   ├── Xresources
│   └── i3xrocks/         # Bar indicators
├── setup/                # Installation scripts
│   ├── install-ubuntu.sh # Full setup for Ubuntu/Regolith
│   ├── install-macos.sh  # Full setup for macOS
│   └── symlinks.sh       # Symlinks only
├── bin/                  # Custom scripts (added to PATH)
│   ├── dotfiles-sync     # Sync configs back to repo
│   └── dotfiles-update   # Pull and re-apply
├── .editorconfig         # Cross-editor formatting rules
└── CLAUDE.md             # AI agent context
```

## Local overrides

Machine-specific configs that shouldn't be version controlled:
- `~/.zsh.local` — extra shell config
- `~/.gitconfig.local` — git credentials, work email, etc.
