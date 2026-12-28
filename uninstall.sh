#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DO_RESTORE=1

for arg in "$@"; do
  case "$arg" in
    --no-restore) DO_RESTORE=0 ;;
    -h|--help)
      echo "Usage: $0 [--no-restore]"
      echo "  --no-restore   Remove Vellum assets without restoring ~/.config/vellum-original-backup"
      exit 0
      ;;
  esac
done

if [[ "$DO_RESTORE" -eq 1 && -x "$SCRIPT_DIR/restore.sh" ]]; then
  "$SCRIPT_DIR/restore.sh" || true
fi

echo "==> Removing Vellum theme assets from ~/.local/share/ ..."
rm -rf \
  "$HOME/.local/share/color-schemes/VellumDark.colors" \
  "$HOME/.local/share/color-schemes/VellumLight.colors" \
  "$HOME/.local/share/union/styles/vellum" \
  "$HOME/.local/share/plasma/desktoptheme/Vellum-Dark" \
  "$HOME/.local/share/plasma/desktoptheme/Vellum-Light" \
  "$HOME/.local/share/plasma/look-and-feel/org.kde.vellum.dark.desktop" \
  "$HOME/.local/share/plasma/look-and-feel/org.kde.vellum.light.desktop" \
  "$HOME/.local/share/aurorae/themes/Vellum-Dark" \
  "$HOME/.local/share/aurorae/themes/Vellum-Light" \
  "$HOME/.local/share/kwin/effects/vellum_origin_popups" \
  "$HOME/.local/share/kwin/effects/vellum_arcs_maximize" \
  "$HOME/.local/share/kwin/effects/vellum_arcs_minimize" \
  "$HOME/.local/share/kwin/effects/vellum_window_spring" \
  "$HOME/.local/share/kwin/effects/vellum_geometry_spring" \
  "$HOME/.local/share/konsole/VellumDark.colorscheme" \
  "$HOME/.local/share/konsole/VellumLight.colorscheme" \
  "$HOME/.local/share/konsole/Vellum.profile" \
  "$HOME/.local/share/org.kde.syntax-highlighting/themes/VellumDark.theme" \
  "$HOME/.local/share/org.kde.syntax-highlighting/themes/VellumLight.theme" \
  "$HOME/.local/share/wallpapers/Vellum-Dark" \
  "$HOME/.local/share/wallpapers/Vellum-Light"

# Ensure Vellum KWin plugin keys are disabled
for eff in vellum_origin_popups vellum_arcs_maximize vellum_arcs_minimize vellum_window_spring vellum_geometry_spring; do
  kwriteconfig6 --file kwinrc --group Plugins --key "${eff}Enabled" false 2>/dev/null || true
done

rm -rf ~/.cache/plasma-svgelements* ~/.cache/plasma_theme_* ~/.cache/union* 2>/dev/null || true

if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
elif command -v qdbus >/dev/null 2>&1; then
  qdbus org.kde.KWin /KWin reconfigure || true
fi

echo "Vellum uninstalled cleanly! (Klassy, WhiteSur icons, and Win10OS cursors were left intact.)"
