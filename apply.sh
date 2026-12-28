#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-dark}"
if [[ "$MODE" != "dark" && "$MODE" != "light" ]]; then
  echo "Usage: $0 [dark|light]"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ensure all Global Theme, Aurorae, Plasma Style & KWin assets are installed first
"$SCRIPT_DIR/install.sh"

# Preserve the user's ORIGINAL pre-Vellum config ONCE — never overwrite on repeat runs!
ORIG_BACKUP="$HOME/.config/vellum-original-backup"
if [[ ! -d "$ORIG_BACKUP" ]]; then
  mkdir -p "$ORIG_BACKUP"
  for f in kdeglobals kwinrc breezerc klassyrc plasmarc ksplashrc kcminputrc krunnerrc katerc dolphinrc kwinrulesrc; do
    if [[ -f "$HOME/.config/$f" ]]; then
      cp -a "$HOME/.config/$f" "$ORIG_BACKUP/$f"
    fi
  done
  for d in gtk-3.0 gtk-4.0; do
    if [[ -d "$HOME/.config/$d" ]]; then
      cp -a "$HOME/.config/$d" "$ORIG_BACKUP/$d"
    fi
  done
  echo "==> Saved original pre-Vellum configs to: $ORIG_BACKUP"
else
  echo "==> Original pre-Vellum backup already preserved at: $ORIG_BACKUP (not overwritten)"
fi

if [[ "$MODE" == "dark" ]]; then
  LOOK_AND_FEEL="org.kde.vellum.dark.desktop"
  COLOR_SCHEME="VellumDark"
  PLASMA_THEME="Vellum-Dark"
  AURORAE_THEME="__aurorae__svg__Vellum-Dark"
  ICON_THEME="WhiteSur-dark"
else
  LOOK_AND_FEEL="org.kde.vellum.light.desktop"
  COLOR_SCHEME="VellumLight"
  PLASMA_THEME="Vellum-Light"
  AURORAE_THEME="__aurorae__svg__Vellum-Light"
  ICON_THEME="WhiteSur"
fi

echo "==> Applying Vellum Global Theme ($MODE)..."

if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
  plasma-apply-lookandfeel -a "$LOOK_AND_FEEL" || true
fi
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
  plasma-apply-colorscheme "$COLOR_SCHEME" || true
fi
if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
  plasma-apply-desktoptheme "$PLASMA_THEME" || true
fi

# Union CSS style + wallpaper accent tinting + Icons & Cursors
kwriteconfig6 --file kdeglobals --group General --key accentColorFromWallpaper true
kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Union
kwriteconfig6 --file kdeglobals --group KDE --key unionStyle vellum
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 1
kwriteconfig6 --file kdeglobals --group KDE --key SingleClick false
if [[ -d "$HOME/.local/share/icons/$ICON_THEME" || -d "/usr/share/icons/$ICON_THEME" ]]; then
  kwriteconfig6 --file kdeglobals --group Icons --key Theme "$ICON_THEME"
fi
if [[ -d "$HOME/.icons/Win10OS-cursors" || -d "$HOME/.local/share/icons/Win10OS-cursors" || -d "/usr/share/icons/Win10OS-cursors" ]]; then
  kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Win10OS-cursors
fi

# Native C++ Klassy Window Decoration (full Breeze settings + translucent Frost titlebar + WhiteSur buttons)
if command -v klassy-settings >/dev/null 2>&1 && [[ -f "$SCRIPT_DIR/config/Vellum.klpw" ]]; then
  klassy-settings -i "$SCRIPT_DIR/config/Vellum.klpw" || true
  klassy-settings -w "Vellum" || true
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.klassy
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Klassy
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize None
else
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "$AURORAE_THEME"
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key BorderSize Tiny
fi

# Splash Screen, Centered Spotlight KRunner & Kate/KWrite Syntax Theme
kwriteconfig6 --file ksplashrc --group KSplash --key Theme "$LOOK_AND_FEEL"
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true
if [[ "$MODE" == "dark" ]]; then
  kwriteconfig6 --file katerc --group "KTextEditor Renderer" --key "Color Theme" "Vellum Dark"
else
  kwriteconfig6 --file katerc --group "KTextEditor Renderer" --key "Color Theme" "Vellum Light"
fi

# KWin Frost Blur, Contrast, Modal Veil (dialogparent), and custom Vellum Scripted Motion Effects
kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 11
kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 0

kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key dialogparentEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key translucencyEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key fadingpopupsEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key squashEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key maximizeEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_fadingpopupsEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_maximizeEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_scaleEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key kinetic_squashEnabled false
kwriteconfig6 --file kwinrc --group Plugins --key dimscreenEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key fullscreenEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key slideEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key slidebackEnabled false
kwriteconfig6 --file kwinrc --group Effect-slide --key HorizontalGap 24
kwriteconfig6 --file kwinrc --group Effect-slide --key SlideBackground true
kwriteconfig6 --file kwinrc --group Plugins --key vellum_origin_popupsEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key vellum_arcs_maximizeEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key vellum_arcs_minimizeEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key vellum_window_springEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key vellum_geometry_springEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key kwin4_effect_geometry_changeEnabled false

# Dolphin inline previews & clean spacing
kwriteconfig6 --file dolphinrc --group IconsMode --key PreviewSize 64
kwriteconfig6 --file dolphinrc --group IconsMode --key IconSize 64
kwriteconfig6 --file dolphinrc --group General --key ShowFullPath false
kwriteconfig6 --file dolphinrc --group General --key UseTabForSplittingView true
kwriteconfig6 --file dolphinrc --group "KFileDialog Settings" --key "Show Inline Previews" true

# KWin Window Rule: Center floating utilities & dialogs (non-destructive merge)
RULE_ID="vellum-centered-utilities"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key Description "Vellum: Center floating utilities & dialogs"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key placement 6
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key placementrule 3
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclass "kcalc|kcolorchooser|kdialog|org.kde.kcolorschemeeditor|xdg-desktop-portal-kde"
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclasscomplete false
kwriteconfig6 --file kwinrulesrc --group "$RULE_ID" --key wmclassmatch 3
EXISTING_RULES="$(kreadconfig6 --file kwinrulesrc --group General --key rules 2>/dev/null || true)"
if [[ -z "$EXISTING_RULES" ]]; then
  kwriteconfig6 --file kwinrulesrc --group General --key rules "$RULE_ID"
  kwriteconfig6 --file kwinrulesrc --group General --key count 1
elif [[ ",$EXISTING_RULES," != *",$RULE_ID,"* ]]; then
  NEW_RULES="${EXISTING_RULES},${RULE_ID}"
  NEW_COUNT="$(awk -F',' '{print NF}' <<< "$NEW_RULES")"
  kwriteconfig6 --file kwinrulesrc --group General --key rules "$NEW_RULES"
  kwriteconfig6 --file kwinrulesrc --group General --key count "$NEW_COUNT"
fi

# GTK3, GTK4 & libadwaita Vellum M3 theme (switch away from stale themes to Breeze + Vellum M3 gtk.css)
mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
cp -f "$SCRIPT_DIR/gtk/vellum-${MODE}-gtk3.css" "$HOME/.config/gtk-3.0/gtk.css"
cp -f "$SCRIPT_DIR/gtk/vellum-${MODE}-gtk4.css" "$HOME/.config/gtk-4.0/gtk.css"
for ini in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
  if [[ -f "$ini" ]]; then
    sed -i 's/^gtk-theme-name=.*/gtk-theme-name=Breeze/' "$ini"
    sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$ini"
    sed -i 's/^gtk-cursor-theme-name=.*/gtk-cursor-theme-name=Win10OS-cursors/' "$ini"
    sed -i 's/^gtk-decoration-layout=.*/gtk-decoration-layout=close,minimize,maximize:/' "$ini"
    if [[ "$MODE" == "dark" ]]; then
      sed -i 's/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=true/' "$ini"
    else
      sed -i 's/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=false/' "$ini"
    fi
  fi
done
if command -v flatpak >/dev/null 2>&1; then
  flatpak override --user --filesystem=xdg-config/gtk-3.0:ro --filesystem=xdg-config/gtk-4.0:ro 2>/dev/null || true
fi

if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.KWin /KWin reconfigure || true
  for eff in slideback fadingpopups scale squash maximize kinetic_fadingpopups kinetic_maximize kinetic_scale kinetic_squash kwin4_effect_geometry_change; do
    qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect "$eff" >/dev/null 2>&1 || true
  done
  for eff in blur contrast dialogparent dimscreen fullscreen slide vellum_origin_popups vellum_arcs_maximize vellum_arcs_minimize vellum_window_spring vellum_geometry_spring; do
    qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect "$eff" >/dev/null 2>&1 || true
  done
elif command -v qdbus >/dev/null 2>&1; then
  qdbus org.kde.KWin /KWin reconfigure || true
fi

echo ""
echo "Vellum Global Theme ($MODE) applied!"
echo "Revert anytime with: ./restore.sh"
