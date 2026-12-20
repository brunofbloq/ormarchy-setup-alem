<div align="center">

<img src="assets/omarchy-logo.svg" alt="Omarchy" width="160"/>

# Omarchy Setup Kit — Alem

**bruno's Omarchy customizations, reproducible.** A snapshot of this machine's
setup — packages, dotfiles, shell/dock config and scripts — so a fresh Omarchy
install can be brought to the same state with one command.

![Omarchy](https://img.shields.io/badge/Omarchy-4.5-89b482?logo=data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciLz4=)
![Arch](https://img.shields.io/badge/Arch%20Linux-1793D1?logo=archlinux&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-rolling-08B8C8)

![Desktop](assets/screenshot.png)

</div>

## The stack

<table>
<tr>
<td align="center"><img src="assets/apps/opencode.svg" width="48"/><br/><b>OpenCode</b><br/><sub>default agent</sub></td>
<td align="center"><img src="assets/apps/agent-orchestrator.png" width="48"/><br/><b>Agent Orchestrator</b><br/><sub>Inc</sub></td>
<td align="center"><img src="assets/apps/hermes.svg" width="48"/><br/><b>Hermes Agent</b><br/><sub>Nous Research</sub></td>
<td align="center"><img src="assets/apps/browseros.png" width="48"/><br/><b>BrowserOS</b><br/><sub>browser + Neo</sub></td>
<td align="center"><img src="assets/apps/superwhisper.png" width="48"/><br/><b>Superwhisper</b><br/><sub>dictation</sub></td>
</tr>
<tr>
<td align="center"><img src="assets/apps/claude.png" width="48"/><br/><b>Claude Desktop</b></td>
<td align="center"><img src="assets/apps/spotify.png" width="48"/><br/><b>Spotify</b></td>
<td align="center"><img src="assets/apps/warp.png" width="48"/><br/><b>Warp Dev</b></td>
<td align="center"><img src="assets/apps/neovim.png" width="48"/><br/><b>Neovim</b><br/><sub>LazyVim</sub></td>
<td align="center"><img src="assets/apps/starship.svg" width="48"/><br/><b>Starship</b></td>
<td align="center"><img src="assets/apps/tmux.svg" width="48"/><br/><b>tmux</b></td>
</tr>
<tr>
<td align="center"><img src="assets/apps/omniroute.svg" width="48"/><br/><b>OmniRoute</b><br/><sub>inference router (npm)</sub></td>
</tr>
</table>

## OS settings changed

Everything below is what this kit applies on top of a bare Omarchy install:

### Bar & dock (`omarchy/shell.json`)
- Bar **position: top**, background **none** (transparent, floating over the wallpaper)
- **Super + B** → hide/show the bar completely (windows reclaim its space when hidden;
  backed by the `~/.local/state/omarchy/toggles/bar-off` flag file)
- Bottom **dock with autohide** — tucks away until you touch the screen edge
- Dock pinned apps: Files (Nautilus), BrowserOS, Warp Dev, foot, OmaWrite
- Idle: **screensaver after 150s**, **lock after 300s**

### Terminals (`alacritty/ foot/ kitty/ ghostty/`)
- JetBrainsMono Nerd Font at **size 8** across all four terminals
- OSC52 copy/paste enabled (remote clipboard through SSH)

### Defaults (`omarchy/defaults/`)
- Default **agent: `opencode`**
- Default **dictation: `superwhisper`**

### Hyprland (`hypr/`)
- `input.lua` — **inverted scrolling** on both mouse wheel and touchpad (`natural_scroll`)
- `bindings.lua` — personal keybinding overrides
- `looknfeel.lua` — animation curves, gaps, rounding tweaks
- (Monitor layout intentionally excluded — hardware specific)

### Branding & hooks (`omarchy/`)
- Custom **about + screensaver text** (bloq.it branding)
- `theme-set` hook syncing **owe** (wallpaper engine) on every theme change

### Services enabled
- `owed.service` — owe wallpaper engine daemon
- `superwhisper.service` — dictation at login

### Needs manual setup after restore
- **OmniRoute** — installs via npm, but its config/routing DB (`~/.config/omniroute/`)
  holds API keys and is intentionally **not** in this kit; reconfigure after install
- App logins (BrowserOS sync, Spotify, Claude, Superwhisper) and GitHub auth

## What's in here

| Path | Purpose |
|------|---------|
| `manifest/repo-packages.txt` | Packages installed beyond the bare Omarchy base (normal repos) |
| `manifest/aur-packages.txt` | AUR-only packages (BrowserOS + neo) |
| `manifest/npm-packages.txt` | Global npm packages (omniroute inference router) |
| `manifest/user-services.txt` | Systemd user services to enable |
| `config/` | Customized dotfiles, mirroring `~/.config` |
| `restore.sh` | Apply everything on a new machine |
| `capture.sh` | Re-sync the kit from this machine after changes |

### What the configs cover

- **Omarchy shell** — bar layout, bottom dock (autohide), branding text, default
  agent (`opencode`) and dictation (`superwhisper`) choices, `10-owe-sync`
  theme-set hook (for the `owe` wallpaper engine)
- **Hyprland** — custom keybindings (`hypr/bindings.lua`), input settings,
  look & feel (animations/gaps/rounding)
- **Terminals** — alacritty, foot, kitty, ghostty
- **Apps** — neovim (LazyVim customizations), tmux, starship, git, btop

### Deliberately NOT in here

- **Steam and games** — excluded by request
- **Monitors** (`hypr/monitors.lua`) — hardware-specific, generated per machine
- **`omarchy install` extras** (docker, dbs, …) — run that yourself first
- **Theme choice** — apply your theme with `omarchy theme set <name>` after restore
  (theme-set hook will sync `owe` automatically)
- **Superwhisper shell plugin** — the symlink in `~/.config/omarchy/plugins/`
  is created by the `superwhisper-bin` package install, nothing to copy
- **Secrets** — no credentials are stored; git config has no tokens

## Using it on a new machine

1. Install Omarchy normally and log in once.
2. Clone the kit: `git clone https://github.com/brunofbloq/ormarchy-setup-alem.git ~/omarchy-setup`
3. Run the optional software you want, e.g. `omarchy install docker dbs`
4. Run `~/omarchy-setup/restore.sh`
   - Existing config files are backed up as `*.bak.<timestamp>` before overwrite.
5. Set your theme (`omarchy theme set …`) and pick a wallpaper.

### Notes

- **warp-terminal-dev** needs Warp's pacman repo, which their installer adds
  to `/etc/pacman.conf`. On a fresh machine install it from the AUR
  (`warp-terminal-dev`) or add the repo manually if the package step fails.
- **claude-desktop** and **spotify** come from the `omarchy` package repo
  (`omarchy install` provides them too; listing them here is harmless).
- After restore, `omarchy restart shell` and `hyprctl reload` are run by the
  script; if you restored over SSH only, restart the shell manually after
  logging into the desktop.
- The AUR packages require an AUR helper — `omarchy pkg aur add` handles that.

## Keeping the kit current

Whenever you change configs or install something new on this machine:

```bash
~/omarchy-setup/capture.sh
git -C ~/omarchy-setup add -A
git -C ~/omarchy-setup commit -m "update setup kit"
git -C ~/omarchy-setup push
```
