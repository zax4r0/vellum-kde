#!/usr/bin/env bash
set -euo pipefail

LATEST_BACKUP="$(ls -dt "$HOME"/.config/vellum-backup-* 2>/dev/null | head -n 1 || true)"
if [[ -z "$LATEST_BACKUP" ]]; then
  echo "No Vellum backup found in ~/.config/vellum-backup-*"
  exit 1
fi

echo "==> Restoring KDE configs from: $LATEST_BACKUP"
for f in kdeglobals kwinrc breezerc plasmarc ksplashrc; do
  if [[ -f "$LATEST_BACKUP/$f" ]]; then
    cp -a "$LATEST_BACKUP/$f" "$HOME/.config/$f"
  fi
done
for d in gtk-3.0 gtk-4.0; do
  if [[ -d "$LATEST_BACKUP/$d" ]]; then
    rm -rf "$HOME/.config/$d"
    cp -a "$LATEST_BACKUP/$d" "$HOME/.config/$d"
  fi
done

if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
elif command -v qdbus >/dev/null 2>&1; then
  qdbus org.kde.KWin /KWin reconfigure || true
fi

echo "Restored! Log out/in or restart apps if needed."
