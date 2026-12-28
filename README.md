# Vellum — KDE Plasma 6.8 Global Theme Pack

A clean, tactile **KDE Plasma 6.8 Global Theme** (`Vellum Dark` & `Vellum Light`) combining **Material 3 (M3)** tonal surface elevation, constant Frost translucency, custom KWin JavaScript motion effects, a native C++ Klassy window decoration preset, Union 6.8 CSS styling, and matching GTK3/GTK4/libadwaita themes — with zero KDE source code modifications.

---

## Quick Start

```bash
git clone https://github.com/zax4r0/vellum-kde.git
cd vellum-kde

# Apply Dark mode (auto-installs missing deps: Klassy, WhiteSur icons, Win10OS cursors,
# backs up your ~/.config/* first, and activates everything live):
./apply.sh dark

# Or Light mode:
./apply.sh light
```

Other options:
```bash
# Install assets only without downloading upstream dependencies:
./install.sh --no-deps

# Revert to your original pre-Vellum KDE & GTK configs (preserved safely across repeat runs):
./restore.sh

# Fully uninstall all Vellum assets and restore original configs:
./uninstall.sh
```

> After installing, **Vellum Dark** and **Vellum Light** also appear natively in **System Settings → Colors & Themes → Global Theme**.

---

## What's Included

| Layer | Component | Details |
| :--- | :--- | :--- |
| **Global Themes** | `org.kde.vellum.dark.desktop`, `org.kde.vellum.light.desktop` | Full Plasma 6 Look-and-Feel packages with custom previews, minimal `Splash.qml`, and optional floating Frost panel layout (`desktop-layout.js`). |
| **Color Schemes** | `VellumDark.colors`, `VellumLight.colors` | Material 3 tonal surface hierarchy (`#0e1217` → `#13171d` → `#171c23` → `#1f252f` → `#272e3a` → `#313948`), soft off-white text (`#e2e6ed`), desaturated M3 tonal blue (`#6ea8fe`), subtle wallpaper tinting (`TintFactor=0.06`). |
| **Qt6 / Union CSS** | `union-style/vellum/` | Built on native Breeze (Union 6.8) with borderless M3 tonal surface contrast, `5px`/`7px` corners, recessed input wells, and Frost popups/menus. |
| **Plasma 6 Styles** | `Vellum-Dark`, `Vellum-Light` | Built on native Breeze with **constant 76% Frost translucency** (`AdaptiveTransparency=false`), `ContrastEffect` blur boost, borderless M3 task pills, buttons, inputs, list items, and pill sliders. |
| **Window Decoration** | `config/Vellum.klpw` (Klassy) + Aurorae fallback | Native C++ Klassy preset: `76%` blurred Frost titlebar, `6px` rounded corners, subtle `1px` M3 contrast outline, left-only monochrome `× − □` buttons (`CairnCentered`) with smooth hover brightness animation and zero background boxes. |
| **KWin Motion Effects** | `vellum_origin_popups`, `vellum_arcs_maximize`, `vellum_arcs_minimize`, `vellum_window_spring`, `vellum_geometry_spring` | Pure KWin 6 JavaScript scripted effects (Origin popups opaque halfway, 60% leading-axis Arcs, critically-damped `OutQuint` springs & tiling/snapping) + built-in `dimscreen`, `dialogparent`, `slideback`, `slide`, and `fullscreen`. |
| **GTK3 / GTK4 / libadwaita** | `gtk/vellum-{dark,light}-gtk{3,4}.css` | Matching M3 tonal surfaces, `5px`/`7px` corners, Frost headers/popovers, monochrome left-only CSD buttons, and Flatpak overrides. |
| **Konsole** | `VellumDark.colorscheme`, `VellumLight.colorscheme`, `Vellum.profile` | Matching M3 slate & daylight palettes with `76%` frosted blur translucency matching the Klassy titlebar. |
| **Kate / KWrite / KDevelop** | `syntax-highlighting/Vellum{Dark,Light}.theme` | Matching `KSyntaxHighlighting` themes with `#13171d` / `#f7f9fc` M3 palettes. |
| **Wallpapers & KRunner** | `wallpapers/Vellum-{Dark,Light}` + centered KRunner | Bundled 4K minimalist tactile wallpapers + centered floating Spotlight-style KRunner (`FreeFloating=true`). |
| **Extras (Browser, Telegram & SDDM)** | `extras/firefox/userChrome.css`, `extras/telegram/Vellum{Dark,Light}.tdesktop-theme`, `extras/sddm/theme.conf.user` | Optional M3 Firefox CSS, drag-and-drop Telegram Desktop themes, and Breeze SDDM dark override. |
| **Icons & Cursors** | Auto-fetched if missing by `install.sh` | **WhiteSur-dark / WhiteSur** icons + **Win10OS-cursors**. |

---

## Optional Polish (Browsers, Konsole & SDDM)

* **Konsole:** Open Konsole → **Settings → Switch Profile → Vellum** to use the bundled `76%` blurred Frost profile matching your Klassy titlebar.
* **Firefox:** Copy `extras/firefox/userChrome.css` into `~/.mozilla/firefox/<profile>/chrome/`, enable `toolkit.legacyUserProfileCustomizations.stylesheets = true` in `about:config`, and set `browser.tabs.inTitlebar = 0` for Vellum's native Klassy Frost titlebar.
* **Chrome / Chromium / Brave:** Right-click the tab bar → **Use system title bar and borders**, and in **Settings → Appearance → Theme** choose **GTK** to inherit Vellum's M3 palette.
* **Telegram Desktop:** Drag and drop `extras/telegram/VellumDark.tdesktop-theme` (or `VellumLight.tdesktop-theme`) into any Telegram Desktop chat and click it to apply.
* **SDDM / Lock Screen:** Go to **System Settings → Colors & Themes → Login Screen (SDDM) → Apply Plasma Settings...** (and optionally `sudo cp extras/sddm/theme.conf.user /usr/share/sddm/themes/breeze/theme.conf.user` for a matching `#13171d` M3 dark login backdrop).

---

## Requirements & Dependencies

* **Required:** KDE Plasma 6.8+ (with `Union` QStyle plugin for Qt6 CSS styling), `kwriteconfig6`, `git` (for auto-fetching icons/cursors).
* **Auto-installed by `install.sh` if missing** (skip with `--no-deps`):
  * **Klassy** (`pacman`/`paru`/`yay`/`dnf`, or build from [paulmcauley/klassy](https://github.com/paulmcauley/klassy))
  * **WhiteSur Icon Theme** ([vinceliuice/WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme))
  * **Win10OS Cursors** ([yeyushengfan258/Win10OS-cursors](https://github.com/yeyushengfan258/Win10OS-cursors))

---

## Credits, Original Authors & Licenses

Vellum builds on and integrates the work of these open-source projects and designers. All upstream works remain under their respective licenses:

| Project / Component | Original Author(s) | Source | License |
| :--- | :--- | :--- | :--- |
| **Tokamak Design Proposal** *(design & motion inspiration)* | Niccolò Venerandi | [The Libre News](https://thelibre.news/a-proposal-for-a-new-kde-styling-system/) · [nicco.love/tokamak](https://nicco.love/tokamak/) | Personal Design Proposal |
| **KDE Plasma Breeze & Union Base** *(base Plasma SVGs & Union CSS)* | KDE Visual Design Group, Arjen Hiemstra, Akseli Lahtinen | [invent.kde.org/plasma/union](https://invent.kde.org/plasma/union) | LGPL-2.1-or-later / BSD-2-Clause |
| **Klassy Window Decoration** *(C++ decoration engine & preset format)* | Paul McAuley | [github.com/paulmcauley/klassy](https://github.com/paulmcauley/klassy) | GPL-2.0 / GPL-3.0 |
| **WhiteSur Icon Theme & Aurorae Geometry** *(icons auto-fetched; Aurorae fallback layout)* | Vince Liuice | [github.com/vinceliuice/WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme) | GPL-3.0 |
| **Win10OS Cursors** *(cursors auto-fetched)* | yeyushengfan258 | [github.com/yeyushengfan258/Win10OS-cursors](https://github.com/yeyushengfan258/Win10OS-cursors) | GPL-3.0 |
| **KWin Scripted Effects API Patterns** *(window grab/cleanup conventions)* | Vlad Zahorodnii, Martin Gräßlin & KWin Contributors | [invent.kde.org/plasma/kwin](https://invent.kde.org/plasma/kwin) | GPL-2.0-or-later |
| **Material Design 3** *(tonal surface elevation principles)* | Google Material Design | [m3.material.io](https://m3.material.io/) | Design Guidelines |

---

## License

This repository as a whole is licensed under the **GNU General Public License v3.0 (GPL-3.0)** — see [LICENSE](LICENSE) for full details. Individual base files inherited from KDE Union (`BSD-2-Clause`) and Plasma Breeze (`LGPL-2.1-or-later`) retain their original SPDX headers and notices.
