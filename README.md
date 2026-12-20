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
<td align="center"><img src="assets/apps/browseros.png" width="48"/><br/><b>BrowserOS</b></td>
<td align="center"><img src="assets/apps/claude.png" width="48"/><br/><b>Claude</b></td>
<td align="center"><img src="assets/apps/spotify.png" width="48"/><br/><b>Spotify</b></td>
<td align="center"><img src="assets/apps/warp.png" width="48"/><br/><b>Warp</b></td>
<td align="center"><img src="assets/apps/neovim.png" width="48"/><br/><b>Neovim</b></td>
<td align="center"><img src="assets/apps/superwhisper.png" width="48"/><br/><b>Superwhisper</b></td>
</tr>
<tr>
<td align="center"><img src="assets/apps/foot.svg" width="48"/><br/><b>foot</b></td>
<td align="center"><img src="assets/apps/alacritty.svg" width="48"/><br/><b>Alacritty</b></td>
<td align="center"><img src="assets/apps/kitty.svg" width="48"/><br/><b>Kitty</b></td>
<td align="center"><img src="assets/apps/ghostty.svg" width="48"/><br/><b>Ghostty</b></td>
<td align="center"><img src="assets/apps/starship.svg" width="48"/><br/><b>Starship</b></td>
<td align="center"><img src="assets/apps/tmux.svg" width="48"/><br/><b>tmux</b></td>
</tr>
</table>

Plus: `owe` wallpaper engine (with the `owed` daemon + theme-set hook), bottom
auto-hiding dock, custom bar layout, branded about/screensaver text, and
`opencode` as the default agent.

## What's in here

| Path | Purpose |
|------|---------|
| `manifest/repo-packages.txt` | Packages installed beyond the bare Omarchy base (normal repos) |
| `manifest/aur-packages.txt` | AUR-only packages (BrowserOS + neo) |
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
