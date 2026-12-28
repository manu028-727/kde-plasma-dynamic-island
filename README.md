<p align="center">
  <img src="assets/readme-banner.svg" alt="Dynamic Island for KDE Plasma 6">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?style=for-the-badge&logo=kde&logoColor=white" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/Status-Alpha-f59e0b?style=for-the-badge" alt="Alpha status">
  <img src="https://img.shields.io/badge/License-GPL--3.0--or--later-22c55e?style=for-the-badge" alt="GPL-3.0-or-later license">
</p>

<p align="center">
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/releases"><img src="https://img.shields.io/github/v/release/manu028-727/kde-plasma-dynamic-island?include_prereleases&sort=semver&style=flat-square&label=release" alt="Latest release"></a>
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/releases"><img src="https://img.shields.io/github/downloads/manu028-727/kde-plasma-dynamic-island/total?style=flat-square" alt="Release downloads"></a>
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/stargazers"><img src="https://img.shields.io/github/stars/manu028-727/kde-plasma-dynamic-island?style=flat-square" alt="GitHub stars"></a>
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/issues"><img src="https://img.shields.io/github/issues/manu028-727/kde-plasma-dynamic-island?style=flat-square" alt="Open issues"></a>
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/commits/main"><img src="https://img.shields.io/github/last-commit/manu028-727/kde-plasma-dynamic-island?style=flat-square" alt="Last commit"></a>
  <a href="https://github.com/manu028-727/kde-plasma-dynamic-island/actions/workflows/ci.yml"><img src="https://github.com/manu028-727/kde-plasma-dynamic-island/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://doc.qt.io/qt-6/qmlapplications.html"><img src="https://img.shields.io/badge/built%20with-QML-41cd52?style=flat-square&logo=qt&logoColor=white" alt="Built with QML"></a>
</p>

A KDE Plasma 6 widget inspired by the iOS/macOS Dynamic Island: a compact black pill for live activity plus a dark floating control-center popup.

## Instability warning

This package is in alpha state. It is usable, but bugs, visual glitches, missing edge cases, or Plasma-version-specific issues may happen while the widget is still evolving.

## Features

- Dedicated compact and expanded activity pills with priority-based switching between music, notifications, downloads/jobs, and keyboard-layout announcements.
- Real MPRIS media controls: previous, play/pause, next, album art, animated audio bars, track/artist, playback progress, and player volume when exposed.
- Plasma notification integration with app icons, images and thumbnails, multi-line previews, an animated unread indicator, and retained notification history.
- Job/download activity progress with status details and pause/resume/cancel when the source job supports it.
- Full-name keyboard-layout switch announcements in an expanded pill.
- Compact panel pill with black glass styling, masked artwork, and concise live activity text that expands into the activity or control-center views.
- New activity opens a temporary floating activity popup for a configurable duration.
- Single-click idle opens the control center popup; single-click during activity reopens the activity popup; double-click opens control center.
- Middle-click toggles media playback.
- Scroll over the island to adjust the active player's volume.
- Screen-aware popup placement keeps the expanded pill and control center within the nearest display while preserving the morph animation.
- A General configuration page controls activity providers, notification previews and images, and popup durations.
- Modular control center with a JSON-backed persistent layout, graphical edit mode, drag-to-swap tiles, corner resizing, a side module palette, and a fallback default module layout.
- Control center modules include user/host/power options, media summary, notifications, volume control, brightness control, Wi-Fi, Bluetooth, battery, power mode, light/dark appearance, Theme shortcut, KDE Connect, and Settings.
- The Network module shows an active connection and its address, with signal strength for connected Wi-Fi. Its indicator describes a network connection; it does not check Internet reachability.

## Install

For the best visual result, install **Panel Colorizer** (`luisbocanegra.panel.colorizer`) first.

Dynamic Island can run without Panel Colorizer in a normal Plasma panel, but Panel Colorizer is required for the included **Dynamic Island Panel** preset because the preset uses it to make the panel background fully transparent.

### KDE Store

Install **Dynamic Island** from Plasma's **Get New Widgets** flow, then add it from the widget picker.

For the best result, put it alone in a small centered top panel:

1. Add a new empty panel.
2. Move it to the top edge.
3. Set the panel length to fit content.
4. Set alignment to center.
5. Set height to about `50 px`. (the widget self adjusts but in my experience it looks best at 50px).
6. Add only **Dynamic Island** to that panel.
7. Set the panel opacity to translucent, or use Panel Colorizer for a fully invisible panel background.

Dynamic Island still works in a normal panel; the dedicated transparent panel is only the intended visual setup.

### Manual Install

Clone the repository and move into the project folder:

```bash
git clone https://github.com/manu028-727/kde-plasma-dynamic-island.git
cd kde-plasma-dynamic-island
```

From this folder:

```bash
kpackagetool6 --type Plasma/Applet --install .
```

If you reinstall after edits:

```bash
kpackagetool6 --type Plasma/Applet --upgrade .
```

Then add **Dynamic Island** from Plasma's widget picker.

#### Optional Panel Preset

This repository includes an optional Plasma panel preset in extras/for users installing from cloning the GitHub repository. It is not shipped in the .plasmoid release or in KDE Store because it requires Panel Colorizer (`luisbocanegra.panel.colorizer`) for the intended transparent panel setup. To install it, from the root of the project folder:

```bash
kpackagetool6 --type Plasma/LayoutTemplate --install extras/layout-template/com.manu028.dynamicisland.panel
```

You can either install it this way or follow the instructions in the KDE Store section to DIY.

After installing it, use Plasma's **Add Panel** menu and choose **Dynamic Island Panel**. The preset creates a small centered top panel, adds this widget, adds Panel Colorizer, hides Panel Colorizer's own widget during normal use, and disables the native panel background for a transparent island panel.

If you edit the preset, upgrade it with:

```bash
kpackagetool6 --type Plasma/LayoutTemplate --upgrade extras/layout-template/com.manu028.dynamicisland.panel
```

## Development and testing

`contents/ui/main.qml` only creates the parts of the island and connects them:

| Folder | What is in it |
| --- | --- |
| `system/` | What is going on: media, notifications, jobs, volume, brightness, network, Bluetooth, KDE Connect, power and the session. Private Plasma modules are loaded from `system/backends/`, so a missing one only costs that feature. |
| `activities/` | What the pill can show. To add an activity, write a provider like `MediaActivity.qml` and list it in `main.qml`. |
| `controlcenter/` | The grid of tiles, its edit mode and its layout. |
| `theme/` | Every colour, font size, corner, distance and duration. |
| `island/` | What the island shows, how it moves there, and the settings. |
| `placement/` | Where the island is, and moving it. |
| `pill/`, `windows/` | The closed island, its gestures and menu, and the three windows it is drawn in. |

The parsers, the placement and the layout maths are plain JavaScript with Node tests that do not need a running Plasma session:

```bash
for test in tests/*.test.cjs; do node "$test"; done
```

QML and JavaScript syntax can be checked with the Qt 6 declarative tools. `qmlformat` validates QML syntax without requiring a Plasma session or the Plasma QML modules; `qmllint` checks the JavaScript helpers one file at a time:

```bash
for file in $(find contents -name '*.qml'); do
  qmlformat "$file" > /dev/null
done
for file in $(find contents -name '*.js'); do
  qmllint "$file"
done
```

On Ubuntu, add `/usr/lib/qt6/bin` to `PATH` first, because the package does not expose the Qt tools globally.

Build the installable archive with the same script used by CI:

```bash
scripts/package.sh
```

The QML tests can be run on a Plasma 6 system with `qmltestrunner`:

```bash
qmltestrunner -input tests
```

CI runs the Node tests, linting, and package validation on pushes and pull requests. Releases are built from `v*` tags; the numeric part of the tag must match `KPlugin.Version` in `metadata.json` (for example, `v0.3.2-alpha` matches version `0.3.2`). Tags containing a suffix such as `-alpha` are published as prereleases.

## Releases

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## Intended Panel Setup

Dynamic Island is designed to sit by itself on a fully transparent, always on top, floating Plasma panel whose width is set to fit its contents. For the intended look and behavior, make the panel content-wide, enable floating mode, set the height to about `50 px`, remove any panel background/opacity, and keep Dynamic Island as the only visible widget on that panel.

KDE Store installs only the plasmoid package itself. The optional panel preset in this repository is provided for manual/GitHub installs because Plasma applets and panel layout templates are separate KDE package types.

## Notes

This targets Plasma 6 and uses the modules below. Those from `brightnesscontrolplugin` on are optional: without one, only its tiles are unavailable.

- `org.kde.plasma.private.mpris`
- `org.kde.notificationmanager`
- `org.kde.plasma.plasmoid`
- `org.kde.plasma.private.brightnesscontrolplugin`
- `org.kde.plasma.private.batterymonitor`
- `org.kde.plasma.private.battery`
- `org.kde.plasma.private.volume`
- `org.kde.plasma.networkmanagement`
- `org.kde.bluezqt`

Downloads appear when the app reports them as Plasma jobs, such as file copies or browser/download integrations that use KDE notifications.

The control center layout is stored in Plasma configuration as JSON and is reset automatically to a default layout when no saved layout exists. In edit mode, drag tiles onto each other to swap placement, use the corner handle to resize, drag items from the side palette to add them, or drop existing tiles onto the palette to hide them.

## Roadmap

Planned and possible directions for the project. Items are not guaranteed and may change.

- **Localization (i18n)** — user-facing QML strings now call `i18n`; translated catalogs and the remaining JavaScript-provided labels (network states and module names) still need work.
- **Accessibility** — core controls now expose accessible names, roles, keyboard activation, and focus indicators; broader screen-reader QA is still planned.
- **Theming options** — configurable pill appearance (corner radius, width, accent color) exposed in the widget configuration.

## Credits

Reading the accent colour of the album art with a canvas, because `Kirigami.ImageColors` could crash Plasma, is an idea from [KDE Dynamic Island](https://github.com/eslam733/kde-dynamic-island) by Eslam Mohamed (GPL-2.0-or-later). So is hiding the island behind full-screen windows.

## License

This project is licensed under the **GNU General Public License v3.0 or later** (GPL-3.0-or-later). The complete license text is available in [LICENSE](LICENSE) and on the [GNU website](https://www.gnu.org/licenses/gpl-3.0.html).

In practical terms, the GPL allows you to:

- Use the widget for any purpose, including personal or commercial use.
- Study how it works and modify the QML or other project files.
- Make and share copies of the original project.
- Share modified versions, including as part of another project.

If you distribute the original or a modified version, you must keep the GPL license and copyright notices, provide recipients with the corresponding source code (or a valid written offer for it), and license the distributed work under the GPL. You should also state clearly what you changed. The license does not require you to publish private modifications that you never distribute.

The software is provided **without warranty**, as described in the GPL. The license covers this project; KDE Plasma and any other software, services, media, or artwork that you use with the widget may have their own licenses and terms.
