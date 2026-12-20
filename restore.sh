#!/usr/bin/env bash
# Restore this machine's Omarchy customizations onto a fresh Omarchy install.
# Usage: ./restore.sh
# Run AFTER installing Omarchy and the optional software:
#   omarchy install docker dbs   (whatever you need), plus the theme you want.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
FAILED=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn:\033[0m %s\n' "$*"; }

if ! command -v omarchy >/dev/null 2>&1; then
  echo "error: omarchy not found. Install Omarchy first: https://omarchy.org" >&2
  exit 1
fi

# ---------------------------------------------------------------- packages ---
log "Installing repository packages"
mapfile -t repo_pkgs < <(grep -vE '^\s*(#|$)' "$KIT/manifest/repo-packages.txt")
for pkg in "${repo_pkgs[@]}"; do
  if pacman -Qi "$pkg" >/dev/null 2>&1; then
    log "  $pkg (already installed)"
  elif ! pacman -S --noconfirm --needed "$pkg"; then
    warn "  failed: $pkg (repo missing? see notes in README about warp-terminal-dev)"
    FAILED=1
  fi
done

log "Installing AUR packages"
mapfile -t aur_pkgs < <(grep -vE '^\s*(#|$)' "$KIT/manifest/aur-packages.txt")
for pkg in "${aur_pkgs[@]}"; do
  if pacman -Qi "$pkg" >/dev/null 2>&1; then
    log "  $pkg (already installed)"
  elif ! omarchy pkg aur add "$pkg"; then
    warn "  failed: $pkg"
    FAILED=1
  fi
done

log "Installing global npm packages"
if command -v npm >/dev/null 2>&1; then
  while IFS= read -r pkg; do
    [ -z "$pkg" ] && continue
    if npm ls -g --depth=0 "$pkg" >/dev/null 2>&1; then
      log "  $pkg (already installed)"
    elif ! npm install -g "$pkg"; then
      warn "  failed: $pkg"
      FAILED=1
    fi
  done < <(grep -vE '^\s*(#|$)' "$KIT/manifest/npm-packages.txt")
else
  warn "npm not found — skipping npm packages (install Node/mise first, then rerun)"
fi

# -------------------------------------------------------------- dotfiles -----
# Copy everything under config/ into ~/.config, backing up any existing file.
log "Applying configuration files"
(
  cd "$KIT/config"
  while IFS= read -r -d '' src; do
    dest="$HOME/.config/${src#./}"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && ! diff -q "$src" "$dest" >/dev/null 2>&1; then
      cp -a "$dest" "$dest.bak.$STAMP"
      log "  ${src#./}  (backup: $(basename "$dest").bak.$STAMP)"
    elif [ -e "$dest" ]; then
      log "  ${src#./}  (unchanged)"
    else
      log "  ${src#./}  (new)"
    fi
    cp -a "$src" "$dest"
  done < <(find . -type f -print0)
)

# Hook scripts must be executable
chmod +x "$HOME/.config/omarchy/hooks/theme-set.d/10-owe-sync" 2>/dev/null || true

# --------------------------------------------------------- user services -----
log "Enabling user services"
while IFS= read -r unit; do
  [ -z "$unit" ] && continue
  if systemctl --user cat "$unit" >/dev/null 2>&1; then
    systemctl --user enable --now "$unit" && log "  $unit"
  else
    warn "  unit not found: $unit (package not installed?)"
  fi
done < <(grep -vE '^\s*(#|$)' "$KIT/manifest/user-services.txt")

# ----------------------------------------------------------------- reload -----
log "Reloading Hyprland and the Omarchy shell"
hyprctl reload >/dev/null 2>&1 || warn "hyprctl reload failed (not inside Hyprland?)"
omarchy restart shell >/dev/null 2>&1 || warn "shell restart failed"

echo
if [ "$FAILED" -eq 0 ]; then
  log "Done. Everything restored."
else
  warn "Done with warnings — review the output above."
fi
log "Manual follow-ups (see README): set your theme, wallpaper, monitor layout, and log into apps."
