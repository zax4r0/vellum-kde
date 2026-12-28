#!/usr/bin/env bash
set -euo pipefail

ORIG_BACKUP="$HOME/.config/vellum-original-backup"
if [[ -d "$ORIG_BACKUP" ]]; then
  BACKUP_SRC="$ORIG_BACKUP"
else
  # Fallback to oldest timestamped backup from earlier versions
  BACKUP_SRC="$(ls -dt "$HOME"/.config/vellum-backup-* 2>/dev/null | tail -n 1 || true)"
fi

if [[ -z "${BACKUP_SRC:-}" || ! -d "$BACKUP_SRC" ]]; then
  echo "No Vellum original backup found in ~/.config/vellum-original-backup"
  exit 1
fi

echo "==> Restoring original pre-Vellum configs from: $BACKUP_SRC"
for f in kdeglobals kwinrc breezerc klassyrc plasmarc ksplashrc kcminputrc krunnerrc katerc dolphinrc kwinrulesrc; do
  if [[ -f "$BACKUP_SRC/$f" ]]; then
    cp -a "$BACKUP_SRC/$f" "$HOME/.config/$f"
  fi
done
for d in gtk-3.0 gtk-4.0; do
  if [[ -d "$BACKUP_SRC/$d" ]]; then
    rm -rf "$HOME/.config/$d"
    cp -a "$BACKUP_SRC/$d" "$HOME/.config/$d"
  fi
done

rm -rf ~/.cache/plasma-svgelements* ~/.cache/plasma_theme_* ~/.cache/union* 2>/dev/null || true

if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
elif command -v qdbus >/dev/null 2>&1; then
  qdbus org.kde.KWin /KWin reconfigure || true
fi

echo "Original configs restored! Log out/in or restart running apps if needed."
