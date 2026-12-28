# Changelog

All notable user-facing changes should be documented here.

## Unreleased

- The pill shows a slim bar when the volume, the microphone or a brightness changes, and short alerts for the charger, a low battery, a connected Bluetooth device and the power mode.
- Notifications have their buttons, for as long as Plasma lets the application answer.
- Added a focus timer with a ring that counts down in the pill, and breaks. It is started from the island's right-click menu or its new control center tile, and goes on after a restart.
- A small dot in the pill shows that the microphone is in use.
- Added settings for the size, the text size and the transparency of the island, and for hiding it while nothing is going on. A shortcut from the widget's settings opens the control center.
- Optional, and off by default: switch Plasma's own pop-ups for notifications, or for volume and brightness, off while the island shows them. Everything is put back when this is switched off or the widget is removed.
- Plasma's "Do not disturb" keeps the island from opening by itself, except for critical notifications.
- Bluetooth is followed live instead of being asked for with `bluetoothctl`.
- New look in the colours of the project's logo, with its own symbols, so it is the same with every icon theme. The text in the pill is larger.
- The pill is as wide as what it shows. When nothing is going on it shows the time, and the battery or the date.
- A ring around the picture in the pill shows how far a song or a download is.
- The island is one shape that opens around its content, with a slight spring. The pill reacts to the first click at once; a second click still opens the control center.
- Music takes its colour from the album art.
- Swipe a notification sideways to dismiss it, in the pill or open.
- An island that opened by itself stays open while the pointer is on it, and one you opened yourself stays until you close it.
- New control center: calmer tiles, lists for notifications and phones, and an edit mode that keeps the size of the tiles, with a tray for the hidden ones. Saved layouts keep working.
- New events no longer close an open control center.
- Clicking a button that is switched off no longer closes the island.
- Fixed KDE Connect showing its "devices found" line as a device.
- Clearer settings page, with a way back to the default tiles.
- **Breaking:** the island no longer lives in a panel. Add the widget to the desktop once and it floats above other windows in its own window; remove the old Dynamic Island panel. If the widget is still in a panel, it acts as an invisible host.
- Press and hold the island to move it. It snaps to the horizontal centre and the top edge, and its position is saved per screen, relative to the screen size.
- The open island grows from wherever the pill is: down from the top half of the screen, up from the bottom half, and sideways only as far as needed to stay on screen.
- Added a right-click menu with Settings, Lock position and Reset position.
- Added an option, on by default, to hide the island while a window is full screen on its monitor.
- Fixed the first notification only showing up in the island once it had expired.
- Fixed ordinary notifications being treated as critical: they were shown in red and took the place of downloads and keyboard layout changes.
- Fixed the brightness tile changing the second screen instead of the first when both can be adjusted.
- Fixed the volume tile showing at most 100% while the volume was higher.
- The island closes when the last thing it was showing is over, instead of switching to a placeholder.
- The island also loads when a private Plasma module is missing, for example without the volume or network widget. Only the tiles that need it are unavailable.
- Fixed `bluetoothctl` processes that never ended on computers where the Bluetooth service is off. It is not used any more.
- Animations follow the animation speed set in Plasma, including switched off.
- Colours, font sizes, corners, distances and durations are in one theme file. Near-identical shades have been merged.
- Split `main.qml` into one file per system integration, activity, tile and window, and added tests for the control center's layout, command output, and opening and closing.
- Pop-ups that open by themselves no longer take the keyboard when the pointer passes over them, and Esc closes the island reliably.

## 0.3.3

- Fixed the control center Media tile showing the title and text of a waiting notification or running job instead of the current track.
- Added regression tests for the Media tile and removed unused components from `main.qml`.

## 0.3.2

- Added Node regression tests for notification text parsing, entity decoding, and emoji-safe truncation, and included the existing network/QML tests in the repository.
- Added push and pull-request CI for tests, QML/JS linting, package validation, and release metadata checks.
- Reduced background connectivity polling so `bluetoothctl`, `nmcli`, and `kdeconnect-cli` only run while the control center is open.
- Stopped the popup from stealing keyboard focus when the pointer passes over it, while keeping click-to-focus and outside-click dismissal.
- Bounded persisted control-center layout rows and aligned palette module sizes with the default layout.
- Made volume handling consistent up to 150% and kept tile settings actions usable when a slider's device is unavailable.
- Fixed suspended job artwork still animating, notification ordering not reflecting the newest item, HTML entity decoding in notification titles, and device lists dropping entries after the first three.
- Added accessible names, roles, keyboard activation, and focus indicators to core controls, plus i18n coverage for remaining UI strings.
- Rounded notification images with the same corner treatment as artwork thumbnails, and fixed a fallback-icon margin binding loop.

## 0.3.1

- Added concrete first-fit placement when adding control center modules by clicking them in the edit palette.
- Improved edit-mode drag placement so tiles reserve the hovered row-major position and displaced tiles move to the next available spot instead of jumping around the grid.
- Fixed wide dragged tiles missing their target when partially overlapping a taller tile.
- Simplified the network list tile into a cleaner connection summary and removed the Wi-Fi signal background fill.
- Fixed network connection indicators and Wi-Fi signal values using active interfaces instead of enabled radios or nearby access points.
- Matched network addresses to their connection, excluded loopback addresses, and added IPv6 address fallback.
- Made network parsing independent of the system language and preserved escaped connection names as plain text.
- Improved narrow network tile headers and disabled their action buttons while editing the layout.
- Hardened progress rendering and activity provider selection against transient invalid runtime data.
- Prevented missing artwork from producing null image URL warnings at startup.
- Made notification dismiss actions respect Plasma's closable state before closing rows.

## 0.3.0

### Activity pills

- Added dedicated compact and expanded layouts for music, notifications, and downloads/jobs, with automatic priority-based switching between active providers.
- Expanded the MPRIS presentation with album artwork, animated audio bars, playback progress and elapsed time, plus previous, play/pause, and next controls.
- Added per-job progress, status details, and pause, resume, and cancel controls when supported by the source application.
- Added expanded keyboard-layout announcements with the full layout name, display name, and short layout code.

### Notifications

- Fixed notification images and thumbnails by supporting Plasma image data and image URLs while keeping the application icon separate.
- Added an expanded multi-line notification preview and a compact pill with an animated unread indicator.
- Added configurable notification body length, preview line count, image visibility, and popup duration.
- Kept timed-out and system-popup-dismissed notifications in Dynamic Island's history until they are closed or cleared from the applet.
- Prevented expired notifications from invoking actions that Plasma has already invalidated.

### Configuration and polish

- Added a General configuration page with independent toggles for music, notification, job, and keyboard-layout activity providers.
- Added configurable durations for notification popups and other ongoing announcements.
- Kept floating popups within the nearest screen's bounds, including when the widget is placed near an edge, without changing the morph animation's origin.
- Made applet-owned labels, menus, checkboxes, and spin boxes follow KDE Plasma's configured font family across regular, demi-bold, and bold text.
- Removed the unsupported `shadowEnabled` property for Plasma 6 compatibility.

## 0.2.2

- Test release to validate the CI packaging workflow.

## 0.2.1

- Improved compatibility for newer Plasma versions

## 0.2.0

- Split the control center editor into its own QML component while keeping the tile renderer in the main island file.
- Moved control center tile bodies into dedicated QML components under `contents/ui/controlcenter/`.
- Extracted control center module metadata, default layout, icons, and size limits into a shared registry.
- Improved control center tile states, compact behavior, notification row sizing, slider feedback, and network/Bluetooth/power summaries.
- Added richer control center connectivity data for wired/Wi-Fi details, IP addresses, Bluetooth adapter/devices, and KDE Connect devices. Improved Notifications and KDE Connect tiles with richer rows, app/device details, quick actions, safer empty states, clearer live state, overflow hints, and compact-friendly quick actions.
- Fixed activity popup routing so new notifications and jobs are not masked by an active media player.
- Fixed the KDE Connect tile trying to open the KCM instead of the app.
- Added an optional Plasma Layout Template panel preset for manual/GitHub installs, including a 50 px centered top panel and Panel Colorizer setup when available.
- Removed unintended accent glow from icon-only and launcher-style control center tiles.
- Fixed the Wi-Fi networks tile showing a tiny signal fill bar when no signal value is available.
- Hardened control-center drag handling, notification row closing, and media button actions against stale runtime objects.
- Hardened control-center grid geometry against invalid host items, tiny popup widths, and non-finite placement values.
- Hardened brightness, volume, progress, Wi-Fi parsing, and layout math against malformed or delayed runtime data.
- Improved edit-mode mouse handling to reduce scroll/drag conflicts.
- Updated the fallback control center layout to match the polished release layout.

## 0.1.2

- Control center edit mode now keeps layout changes in a draft until Save is pressed.
- Added Cancel and Reset-to-default-draft actions for safer layout editing.
- Added a reserved-space preview while dragging tiles in the editable grid.

## 0.1.1

- Improved Dynamic Island sizing, popup positioning, media controls, and morph animation behavior.
- Added modular JSON-backed control center editing with draggable and resizable tiles.
- Added control center modules for user/power, media, notifications, volume, brightness, Wi-Fi, Bluetooth, battery, power mode, appearance, Theme, KDE Connect, and Settings.

## 0.1.0

- Initial public KDE Plasma 6 Dynamic Island widget release.
