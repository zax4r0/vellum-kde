# Vellum — Complete KDE Plasma 6.8 Global Theme Pack

A shareable, zero-C++-patch **KDE Plasma 6.8 Global Theme** (`Vellum Dark` & `Vellum Light`) combining Niccolò Venerandi's **Tokamak** design system with **Material 3 (M3)** tonal surface elevation, constant Frost translucency, custom KWin JavaScript motion effects, Klassy window decorations, and unified GTK3/GTK4/libadwaita styling.

---

## Quick Start (One Command)

```bash
# Apply Dark mode (auto-installs missing deps: Klassy, WhiteSur icons, Win10OS cursors,
# backs up your ~/.config/* first, and activates everything live):
./apply.sh dark

# Or Light mode:
./apply.sh light

# Install assets only without downloading upstream deps:
./install.sh --no-deps

# Revert to your exact previous KDE & GTK configs at any time:
./restore.sh
```

> After installation, **Vellum Dark** and **Vellum Light** also appear natively in **System Settings → Colors & Themes → Global Theme**.

---

## What's Included

| Layer | Component | Details |
| :--- | :--- | :--- |
| **Global Themes** | `org.kde.vellum.dark.desktop`, `org.kde.vellum.light.desktop` | Full Plasma 6 Look-and-Feel packages with custom previews & minimal `Splash.qml`. |
| **Color Schemes** | `VellumDark.colors`, `VellumLight.colors` | Material 3 tonal surface steps (`#0e1217` → `#13171d` → `#171c23` → `#1f252f` → `#272e3a` → `#313948`), soft off-white text (`#e2e6ed`), desaturated M3 tonal blue (`#6ea8fe`), subtle wallpaper tinting (`TintFactor=0.06`). Zero cyberpunk/neon. |
| **Qt6 / Union CSS** | `union-style/vellum/` | Built on native Breeze (Union 6.8) with borderless M3 tonal surface contrast, `5px`/`7px` corners, recessed input wells, and Frost popups/menus. |
| **Plasma 6 Styles** | `Vellum-Dark`, `Vellum-Light` | Built on native Breeze with **constant 76% Frost translucency** (`AdaptiveTransparency=false`), `ContrastEffect` blur boost, borderless M3 task pills, buttons, inputs, list items, and pill sliders. |
| **Window Decoration** | `config/Vellum.klpw` (Klassy) + Aurorae fallback | Native C++ Klassy preset: `76%` blurred Frost titlebar, `6px` rounded corners, `1px` subtle M3 contrast outline, left-only monochrome `× − □` buttons (`CairnCentered`) with smooth hover brightness animation and zero background boxes. |
| **KWin Motion Effects** | `vellum_origin_popups`, `vellum_arcs_maximize`, `vellum_arcs_minimize`, `vellum_window_spring` | Pure KWin 6 JavaScript scripted effects implementing Tokamak's Origin popups (opaque halfway through), 60% leading-axis Arcs (swapped on reverse), and critically-damped `OutQuint` springs. |
| **GTK3 / GTK4 / libadwaita** | `gtk/vellum-{dark,light}-gtk{3,4}.css` | Matching M3 tonal surfaces, `5px`/`7px` corners, Frost headers/popovers, monochrome left-only CSD buttons, and Flatpak overrides. |
| **Konsole** | `VellumDark.colorscheme`, `VellumLight.colorscheme` | Matching M3 slate & daylight terminal palettes. |
| **Icons & Cursors** | Auto-fetched if missing by `install.sh` | **WhiteSur-dark / WhiteSur** icons + **Win10OS-cursors**. |

---

## Dependencies

* **Required:** KDE Plasma 6.8+ (with `Union` QStyle plugin for Qt6 CSS styling), `kwriteconfig6`, `git` (for auto-fetching icons/cursors).
* **Auto-installed by `install.sh` if missing** (skip with `--no-deps`):
  * **Klassy** (`klassy` via `pacman`/`paru`/`yay`/`dnf`, or build from [paulmcauley/klassy](https://github.com/paulmcauley/klassy))
  * **WhiteSur Icon Theme** ([vinceliuice/WhiteSur-icon-theme](https://github.com/vinceliuice/WhiteSur-icon-theme))
  * **Win10OS Cursors** ([yeyushengfan258/Win10OS-cursors](https://github.com/yeyushengfan258/Win10OS-cursors))

---

## Credits & Attribution

This pack builds on and integrates the incredible work of the open-source community:

* **Tokamak Design System Proposal:** [Niccolò Venerandi](https://thelibre.news/a-proposal-for-a-new-kde-styling-system/) ([nicco.love/tokamak](https://nicco.love/tokamak/))
* **Klassy Window Decoration:** [Paul McAuley](https://github.com/paulmcauley/klassy) (GPL-2.0 / GPL-3.0)
* **WhiteSur Icon Theme:** [Vince Liuice](https://github.com/vinceliuice/WhiteSur-icon-theme) (GPL-3.0)
* **Win10OS Cursors:** [yeyushengfan258](https://github.com/yeyushengfan258/Win10OS-cursors) (GPL-3.0)
* **Breeze & Union Base:** KDE Visual Design Group & Plasma Union team (LGPL / BSD-2-Clause)
* **Tonal Surface Hierarchy Principles:** [Material Design 3](https://m3.material.io/)
