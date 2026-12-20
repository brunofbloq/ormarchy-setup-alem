#!/usr/bin/env bash
# Re-capture the current customizations from this machine into the kit.
# Run this on the ORIGINAL machine whenever you change your setup,
# then `git commit` the kit so the restore stays up to date.
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

log "Refreshing config/ from ~/.config"
rm -rf "$KIT/config"
mkdir -p "$KIT/config/omarchy/hooks/theme-set.d" "$KIT/config/hypr"

# Omarchy
cp ~/.config/omarchy/shell.json "$KIT/config/omarchy/"
cp -r ~/.config/omarchy/branding "$KIT/config/omarchy/"
cp -r ~/.config/omarchy/defaults  "$KIT/config/omarchy/"
rm -f "$KIT/config/omarchy/defaults/"*.lock
[ -f ~/.config/omarchy/hooks/theme-set.d/10-owe-sync ] && \
  cp ~/.config/omarchy/hooks/theme-set.d/10-owe-sync "$KIT/config/omarchy/hooks/theme-set.d/"

# Hyprland (machine-specific files intentionally excluded)
cp ~/.config/hypr/bindings.lua ~/.config/hypr/input.lua ~/.config/hypr/looknfeel.lua "$KIT/config/hypr/"

# Terminals and app configs
for d in alacritty foot kitty ghostty git btop nvim tmux; do
  [ -d ~/.config/$d ] && { mkdir -p "$KIT/config/$d"; cp -r ~/.config/$d/. "$KIT/config/$d/"; }
done
[ -f ~/.config/starship.toml ] && cp ~/.config/starship.toml "$KIT/config/"
# Strip machine-specific gh credential helpers from the git config copy
[ -f "$KIT/config/git/config" ] && sed -i '/^\[credential /{N;N;d}' "$KIT/config/git/config"
# Don't carry restore-script backups into the kit
find "$KIT/config" -name '*.bak.*' -delete

log "Refreshing package manifests"
{
  echo "# pacman/omarchy repo packages installed beyond a bare Omarchy setup"
  echo "# (steam + game deps, microcode and omarchy core excluded)"
  comm -13 <(cat /usr/share/omarchy/install/omarchy-{base,other,x86_64-only}.packages 2>/dev/null \
             | grep -v '^#' | awk '{print $1}' | sort -u) \
           <(pacman -Qeq | sort) \
  | grep -vE '^(steam|.*steam.*|lib32.*|.*-ucode|efibootmgr|mkinitcpio|omarchy.*|openssh|sudo|fuse2|nvidia.*)$'
} > "$KIT/manifest/repo-packages.txt"

{
  echo "# AUR-only packages"
  pacman -Qmq
} > "$KIT/manifest/aur-packages.txt"

if command -v npm >/dev/null 2>&1; then
  {
    echo "# Global npm packages (installed with \`npm install -g\`)"
    echo "# Node itself comes via mise (omarchy install dbs)"
    npm ls -g --depth=0 --json 2>/dev/null \
      | python3 -c "import json,sys; [print(p) for p in json.load(sys.stdin).get('dependencies',{}) if p not in ('npm','corepack')]"
  } > "$KIT/manifest/npm-packages.txt"
fi

log "Done. Review and commit:  git -C $KIT add -A && git -C $KIT commit -m 'update kit'"
