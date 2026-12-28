#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DEPS=1

for arg in "$@"; do
  case "$arg" in
    --no-deps) INSTALL_DEPS=0 ;;
    -h|--help)
      echo "Usage: $0 [--no-deps]"
      echo "  --no-deps   Skip automatic download/install of Klassy, WhiteSur icons, and Win10OS cursors"
      exit 0
      ;;
  esac
done

echo "==> Installing Vellum x M3 Global Themes, Plasma Styles, Union Style, KWin Motion Effects & Assets..."

mkdir -p \
  "$HOME/.local/share/color-schemes" \
  "$HOME/.local/share/union/styles" \
  "$HOME/.local/share/plasma/desktoptheme" \
  "$HOME/.local/share/plasma/look-and-feel" \
  "$HOME/.local/share/aurorae/themes" \
  "$HOME/.local/share/kwin/effects" \
  "$HOME/.local/share/konsole" \
  "$HOME/.local/share/org.kde.syntax-highlighting/themes" \
  "$HOME/.local/share/wallpapers" \
  "$HOME/.local/share/icons" \
  "$HOME/.icons"

# 1. Color Schemes (Light & Dark)
cp -f "$SCRIPT_DIR/color-schemes/VellumLight.colors" "$HOME/.local/share/color-schemes/"
cp -f "$SCRIPT_DIR/color-schemes/VellumDark.colors" "$HOME/.local/share/color-schemes/"

# 2. Union 6.8 CSS Style
rm -rf "$HOME/.local/share/union/styles/vellum"
cp -r "$SCRIPT_DIR/union-style/vellum" "$HOME/.local/share/union/styles/vellum"

# 3. Complete Plasma 6 Desktop Themes (Light & Dark)
rm -rf "$HOME/.local/share/plasma/desktoptheme/Vellum-Light" "$HOME/.local/share/plasma/desktoptheme/Vellum-Dark"
cp -r "$SCRIPT_DIR/plasma-desktoptheme/Vellum-Light" "$HOME/.local/share/plasma/desktoptheme/"
cp -r "$SCRIPT_DIR/plasma-desktoptheme/Vellum-Dark" "$HOME/.local/share/plasma/desktoptheme/"

# 4. Aurorae v2 Fallback Window Decorations (Light & Dark)
rm -rf "$HOME/.local/share/aurorae/themes/Vellum-Light" "$HOME/.local/share/aurorae/themes/Vellum-Dark"
cp -r "$SCRIPT_DIR/aurorae-themes/Vellum-Light" "$HOME/.local/share/aurorae/themes/"
cp -r "$SCRIPT_DIR/aurorae-themes/Vellum-Dark" "$HOME/.local/share/aurorae/themes/"

# 5. Plasma 6 Global Themes (Look-and-Feel + Splash)
rm -rf "$HOME/.local/share/plasma/look-and-feel/org.kde.vellum.dark.desktop" \
       "$HOME/.local/share/plasma/look-and-feel/org.kde.vellum.light.desktop"
cp -r "$SCRIPT_DIR/look-and-feel/org.kde.vellum.dark.desktop" "$HOME/.local/share/plasma/look-and-feel/"
cp -r "$SCRIPT_DIR/look-and-feel/org.kde.vellum.light.desktop" "$HOME/.local/share/plasma/look-and-feel/"

# 6. Custom Vellum KWin Scripted Animation Effects
for eff in vellum_origin_popups vellum_arcs_maximize vellum_arcs_minimize vellum_window_spring vellum_geometry_spring; do
  rm -rf "$HOME/.local/share/kwin/effects/$eff"
  cp -r "$SCRIPT_DIR/kwin-effects/$eff" "$HOME/.local/share/kwin/effects/"
done

# 7. Konsole Color Schemes & Profile, Kate/KWrite Syntax Themes, 4K Wallpapers
cp -f "$SCRIPT_DIR/konsole/VellumLight.colorscheme" "$HOME/.local/share/konsole/"
cp -f "$SCRIPT_DIR/konsole/VellumDark.colorscheme" "$HOME/.local/share/konsole/"
cp -f "$SCRIPT_DIR/konsole/Vellum.profile" "$HOME/.local/share/konsole/"
cp -f "$SCRIPT_DIR/syntax-highlighting/VellumDark.theme" "$HOME/.local/share/org.kde.syntax-highlighting/themes/"
cp -f "$SCRIPT_DIR/syntax-highlighting/VellumLight.theme" "$HOME/.local/share/org.kde.syntax-highlighting/themes/"
rm -rf "$HOME/.local/share/wallpapers/Vellum-Dark" "$HOME/.local/share/wallpapers/Vellum-Light"
cp -r "$SCRIPT_DIR/wallpapers/Vellum-Dark" "$HOME/.local/share/wallpapers/"
cp -r "$SCRIPT_DIR/wallpapers/Vellum-Light" "$HOME/.local/share/wallpapers/"

# 8. Optional Upstream Dependencies (Klassy, WhiteSur Icons, Win10OS Cursors)
if [[ "$INSTALL_DEPS" -eq 1 ]]; then
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  # 8a. Klassy Window Decoration (by Paul McAuley — https://github.com/paulmcauley/klassy)
  if ! command -v klassy-settings >/dev/null 2>&1; then
    echo "==> Klassy not found. Attempting to install Klassy..."
    if command -v pacman >/dev/null 2>&1 && pacman -Si klassy >/dev/null 2>&1; then
      sudo pacman -Syu --needed klassy || true
    elif command -v paru >/dev/null 2>&1; then
      paru -S --needed klassy || true
    elif command -v yay >/dev/null 2>&1; then
      yay -S --needed klassy || true
    elif command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y klassy || true
    else
      echo "    [Note] Install Klassy manually from https://github.com/paulmcauley/klassy (will fall back to Aurorae otherwise)."
    fi
  else
    echo "  [OK] Klassy already installed."
  fi

  # 8b. WhiteSur Icon Theme (by Vince Liuice — https://github.com/vinceliuice/WhiteSur-icon-theme)
  if [[ ! -d "$HOME/.local/share/icons/WhiteSur-dark" && ! -d "/usr/share/icons/WhiteSur-dark" ]]; then
    echo "==> WhiteSur Icon Theme not found. Downloading from upstream GitHub (vinceliuice/WhiteSur-icon-theme)..."
    if command -v git >/dev/null 2>&1; then
      git clone --depth=1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP_DIR/WhiteSur-icon-theme"
      "$TMP_DIR/WhiteSur-icon-theme/install.sh" -d "$HOME/.local/share/icons"
    else
      echo "    [Note] git not found — install WhiteSur icons manually from https://github.com/vinceliuice/WhiteSur-icon-theme"
    fi
  else
    echo "  [OK] WhiteSur Icon Theme already installed."
  fi

  # 8c. Win10OS Cursors (by yeyushengfan258 — https://github.com/yeyushengfan258/Win10OS-cursors)
  if [[ ! -d "$HOME/.icons/Win10OS-cursors" && ! -d "$HOME/.local/share/icons/Win10OS-cursors" && ! -d "/usr/share/icons/Win10OS-cursors" ]]; then
    echo "==> Win10OS Cursors not found. Downloading from upstream GitHub (yeyushengfan258/Win10OS-cursors)..."
    if command -v git >/dev/null 2>&1; then
      git clone --depth=1 https://github.com/yeyushengfan258/Win10OS-cursors.git "$TMP_DIR/Win10OS-cursors"
      if [[ -d "$TMP_DIR/Win10OS-cursors/dist" ]]; then
        cp -r "$TMP_DIR/Win10OS-cursors/dist" "$HOME/.icons/Win10OS-cursors"
      elif [[ -x "$TMP_DIR/Win10OS-cursors/install.sh" ]]; then
        (cd "$TMP_DIR/Win10OS-cursors" && ./install.sh)
      fi
    else
      echo "    [Note] git not found — install Win10OS cursors manually from https://github.com/yeyushengfan258/Win10OS-cursors"
    fi
  else
    echo "  [OK] Win10OS Cursors already installed."
  fi
fi

echo ""
echo "Done! Installed:"
echo "  - Global Themes: Vellum Dark, Vellum Light (with Splash screens)"
echo "  - Plasma 6 Styles: Vellum-Dark, Vellum-Light (constant Frost translucency + M3 borderless widgets)"
echo "  - Union CSS Style: vellum"
echo "  - Color Schemes: VellumDark, VellumLight"
echo "  - KWin Motion Effects: vellum_origin_popups, vellum_arcs_maximize, vellum_arcs_minimize, vellum_window_spring"
echo "  - Window Decorations: Klassy preset (Vellum.klpw) + Aurorae fallback"
echo "  - Konsole Themes: VellumDark, VellumLight"
echo "  - Icons & Cursors: WhiteSur-dark / WhiteSur + Win10OS-cursors"
