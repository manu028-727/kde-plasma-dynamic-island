<p align="center">
  <img src="assets/readme-banner.svg" alt="Dynamic Island for KDE Plasma 6">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?style=for-the-badge&logo=kde&logoColor=white" alt="KDE Plasma 6">
  <img src="https://img.shields.io/badge/Status-Beta-0ea5e9?style=for-the-badge" alt="Beta status">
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

A KDE Plasma 6 widget inspired by the iOS/macOS Dynamic Island. You add it to the desktop once, and a small black pill floats above your windows, exactly where you put it. It shows what is going on, opens when something happens, and holds a control center.

![The island open over a text editor, playing a song](assets/screenshots/music.webp)

| What the pill shows | The control center |
| --- | --- |
| ![Seven states of the pill: music with the focus timer in a bubble next to it, a file transfer, the volume, a Bluetooth device, music, a critical notification, and the time with the battery](assets/screenshots/pill.webp) | ![The control center with tiles for the user, media, volume, brightness, the network, Bluetooth, the sound, do not disturb, notifications, KDE Connect, the focus timer and the settings](assets/screenshots/control-center.webp) |

## Beta

This is beta software. It is used on a desktop computer with Plasma 6.8 and on a laptop, and has been tried out with every version from Plasma 6.2 to 6.8 in a test environment. Two monitors with different scales and a touch screen have only been tried out there as well. Please [report](https://github.com/manu028-727/kde-plasma-dynamic-island/issues/new/choose) what doesn't work on yours.

## Features

**In the pill**

- Music and videos with album art, a ring for the progress, and an accent colour taken from the art. Open it to jump in the song, shuffle, repeat, switch between players or bring the player to the front.
- Notifications with their icon, picture, text and buttons, when they arrive. Afterwards they are in the control center until you dismiss them, and a small dot says that there are new ones. Only a critical one stays in the pill. Messages can be answered right there, if the application offers it.
- Downloads and file transfers with their progress, and pause, resume and cancel when the application allows it. Several are shown together, and each one when you open them. It also says when one is finished or has failed.
- A slim bar when the volume, the microphone or a brightness changes.
- Short alerts: charger connected or removed, low battery, Bluetooth device connected, power mode changed.
- A focus timer with breaks, and a plain timer for anything else, with a ring that counts down and a sound at the end. Both can run at once.
- Keyboard layout changes, and small signs while the camera or the microphone is in use, or a crossed out microphone if it is muted meanwhile.
- Two things at once: the pill splits, and a small bubble next to it shows the second one, such as the minutes left on the timer while the song stays in the pill.
- When nothing is going on, the pill is black, and shows the time with the battery or the date while the pointer is on it. You can choose what it shows, for example the battery of your phone or the day as a ring, and whether it always does.

**Around it**

- Hold and drag it anywhere. Its position is saved per screen and survives restarts and changes of resolution or scale.
- It hides while a window is full screen on its monitor, and only takes the keyboard when you click into it. No notification ever opens over a full-screen window; the island tells you afterwards.
- It follows Plasma's animation speed, including no animations. With a very quick one it goes only part of the way, so that nothing seems to jump.
- Its accent colour is its own blue, that of your desktop, one that you pick, or that of the album cover while music plays.
- It speaks English and Italian, following Plasma's language. German, Spanish and French [wait for somebody to read them](#translations).

**Control center**

- As high as its tiles, up to a share of the screen that you set.
- Presets for the tiles: three come with it, and you can save your own with a name.
- Small tiles for the network, Bluetooth, batteries, the sound, notifications and KDE Connect open their whole list with a click.
- A grid of tiles that you can move, resize and hide: user and power, media, volume, sound output, app volumes, microphone, brightness, network, Bluetooth, do not disturb, notifications, KDE Connect, batteries, power mode, light and dark, theme, timer and settings.
- Phones, tablets and other computers through KDE Connect: their battery, also when they were last there, and a view for each with what it supports, such as sending files or the clipboard, ringing it, or opening its files. Music and videos that play on them are there too, and not in the pill.
- Hold files, a link or text over the island to send them: it opens with a field for each device, and you drop them on the right one. For a phone that isn't there, they wait for up to ten minutes.
- The larger a tile, the more it has: buttons for the usual timers, shortcuts to the pages of System Settings, or all ways to lock, leave and shut down. Restarting and shutting down go through Plasma, which asks first and lets applications save.
- Wi-Fi networks nearby: a click connects, and a new one asks for its password right in the list. The network tile also has the other connections with their address, and connects and disconnects the VPNs that are set up. It shows that there is a network, not whether the Internet can be reached.
- Bluetooth: connect and disconnect your devices, and search for new ones and pair them. Both lists only search while you look at them.
- The batteries of the computer, the mouse, the keyboard, headphones and the phone in one tile.
- One tile for both timers, with the usual times, work and breaks.

## Install

1. Install **Dynamic Island** from Plasma's **Get New Widgets**, or [from GitHub](#from-github).
2. Add it to the desktop: right-click the desktop, open the widget list and drag **Dynamic Island** onto it. Add it only once, also with several monitors: you can drag the island from one to another.
3. The island appears where you dropped the widget, as a small black pill. Press and hold it, then drag it where you want. It snaps to the middle and to the top edge of the screen.

The widget on the desktop is invisible, because the island floats in its own window. In the desktop's edit mode it shows up as a small outline, so you can select and remove it.

### From GitHub

```bash
git clone https://github.com/manu028-727/kde-plasma-dynamic-island.git
cd kde-plasma-dynamic-island
kpackagetool6 --type Plasma/Applet --install .
```

To update, run `git pull` and then:

```bash
kpackagetool6 --type Plasma/Applet --upgrade .
systemctl --user restart plasma-plasmashell.service
```

### Coming from 0.3 or older

The island no longer lives in a panel, and Panel Colorizer is not needed any more.

- **To start afresh:** add the widget to the desktop as above and remove the old Dynamic Island panel. The new widget starts with the default settings and tiles.
- **To keep your settings and tiles:** leave the widget in its panel. The island floats from there as well. A panel with nothing else in it stays visible as a small empty square, unless it is transparent.

If you installed the old panel preset, remove it with:

```bash
kpackagetool6 --type Plasma/LayoutTemplate --remove com.manu028.dynamicisland.panel
```

## Using it

| Do this | And this happens |
| --- | --- |
| Click | Opens what the pill is showing, or the control center when nothing is going on |
| Double-click | Opens the control center |
| Middle-click | Plays or pauses |
| Scroll on the pill or the open music | Changes the volume |
| Swipe sideways | Dismisses a notification |
| Click the bubble | Opens what is in it. What was open before goes into the bubble |
| Middle-click the bubble | Pauses the music, the timer or the download |
| Swipe the bubble | Puts it away until it has something new |
| Hold and drag | Moves the island |
| Right-click | Control center, swap pill and bubble, focus timer, plain timer, settings, lock position, reset position |
| Esc, or click elsewhere | Closes it |

With a touch screen, a tap is a click. Hold the pill or the bubble and let go without moving it to open the menu.

In the control center, right-click a tile for what its small buttons do. Click the symbol of the volume to mute it.

To arrange the tiles, right-click one and choose **Edit tiles**, or click the button below the last one. They keep showing what they always do, so you see at once what you get:

- **Move** a tile by dragging it, wherever you take hold of it. A blue frame shows where it goes. Dropped on others, it changes places with them if they fit, and otherwise they make room.
- **Resize** it at its left, right or lower edge, or at a lower corner. A click on it offers the sizes in which it shows something else.
- **Hide** it with the minus in its corner. **Add tiles** has all that are hidden, with what each of them does: click one, or drag it out to where you want it.
- **Presets** changes all of them at once, and saves the tiles as they are with a name of your own.

Every change counts right away, and **Undo** (or Ctrl+Z) takes back one after the other until the island closes. A right click on a tile also hides it, or offers its sizes, without going there first. With a finger, tap a tile to choose it, or rest on it for a moment to pick it up.

The settings cover the island's size, text size, transparency and accent colour, what the pill does while nothing is going on, the height and the title of the control center, what it shows and for how long, the bubble, the lengths of the focus timer, and the sound of the timers. A shortcut on the **Keyboard Shortcuts** page opens the control center.

### With the keyboard or a screen reader

Set a shortcut on the **Keyboard Shortcuts** page of the settings to open the control center. In it, Tab goes from tile to tile, Enter or Space uses one, the arrow keys change a slider, the menu key opens the menu of a tile, and Esc closes it. Delete dismisses a notification. While something is open next to the bubble, Ctrl+Tab switches between the two.

While the tiles are edited, the arrow keys move the selected one, Shift and the arrow keys resize it, Delete hides it, and Ctrl+Z takes back the last change. After the last tile, Tab goes to the buttons below. On the page with the other tiles, Enter adds one. On a preset, Enter shows it, F2 renames it and Delete removes it.

Everything has a name for screen readers. With Qt 6.8 or later, alerts and the end of the focus timer are also spoken, and so are notifications and the volume if the island shows them instead of Plasma.

### Instead of Plasma's own pop-ups

The island can be the only one that shows notifications. Switch off **Notifications** in the settings of the system tray, under **Entries**. The island notices that, and from then on also plays the sounds, follows Do not disturb, and tells applications when their notification is over. Plasma's notification settings still count, also those for single applications.

To keep Plasma's widget and only lose its pop-ups, there are two settings, both off by default. Plasma has no finer switches for them, so they do a little more than that:

- **Notifications:** this turns on Plasma's Do not disturb, so notifications make no sound either.
- **Volume and brightness:** this also hides Plasma's other messages of that kind, such as the one for the touchpad.

Both are put back when you untick them or remove the widget.

## Good to know

- With Plasma 6.2 and 6.3, the buttons of a notification only work until Plasma's own pop-up is gone, which is after about five seconds. If the island shows notifications [instead of Plasma](#instead-of-plasmas-own-pop-ups), in either of the two ways, they work for as long as the notification is there.
- With a wrong Wi-Fi password, Plasma may also ask for it in a window of its own. Either way is fine: the password in one of them is enough.
- On an iPhone, KDE Connect only works while its app is open on the screen. The island shows its last known battery until then.
- Downloads appear when the application reports them to Plasma, as file copies and Plasma's browser integration do.
- It is made for Wayland. X11 isn't supported.
- After a menu has been closed with a tap on the desktop, the next tap does nothing. That is the same with Plasma's own menus.

## Requirements

Plasma 6.2 or later. The island also starts with 6.0, but without the volume, the brightness, the battery and connected Bluetooth devices. It uses these parts of it, which most distributions install with the desktop:

- `org.kde.plasma.plasmoid`, `org.kde.plasma.core`, `org.kde.plasma.extras`
- `org.kde.plasma.private.mpris`, `org.kde.notificationmanager`, `org.kde.taskmanager`, `org.kde.plasma.workspace.keyboardlayout`
- `org.kde.kirigami`, `org.kde.coreaddons`, `org.kde.kcmutils`

These are optional. Without one, only what needs it is unavailable:

| Module | Used for |
| --- | --- |
| `org.kde.plasma.plasma5support` | Everything that needs a command: network details and VPNs, the sound of the timers, the accent colour of the desktop, pages of the settings, and hiding Plasma's pop-ups for volume and brightness |
| `org.kde.plasma.private.volume` | Volume, sound output, app volumes, and everything about the microphone |
| `org.kde.plasma.private.brightnesscontrolplugin` | Brightness, light and dark |
| `org.kde.plasma.private.battery`, `org.kde.plasma.private.batterymonitor` | Battery, power mode |
| `org.kde.plasma.networkmanagement` and `nmcli` | Network, Wi-Fi networks nearby |
| `org.kde.bluezqt`, and `bluedevil-wizard` for keyboards | Bluetooth, pairing |
| `org.kde.plasma.private.sessions` | Which ways to leave the computer offers. Without it, they are all shown and use commands |
| `org.kde.pipewire.monitor` | The sign for the camera |
| `pw-play` or `paplay`, and a sound theme with `alarm-clock-elapsed` | The sound of the timers |
| `org.kde.plasma.clock` | The time in the pill, without a timer of its own |
| `org.kde.kdeconnect` | KDE Connect. Without it, only `kdeconnect-cli` is used, which knows less about the devices |
| `QtQuick.Dialogs` | Choosing files to send |
| `org.kde.kquickcontrols` | Picking a colour of your own |
| `kreadconfig6` | Using the accent colour of the desktop |
| `org.kde.layershell` | Keeping the island in its place over a panel, from Plasma 6.8 on |

## Development and testing

If you would like to help, [CONTRIBUTING.md](CONTRIBUTING.md) says what is needed most and how to send a change.

`contents/ui/main.qml` only creates the parts of the island and connects them:

| Folder | What is in it |
| --- | --- |
| `system/` | What is going on: media, notifications, jobs, volume, brightness, network, Bluetooth, KDE Connect, power and the session. Private Plasma modules are loaded from `system/backends/`, so a missing one only costs that feature. |
| `activities/` | What the pill can show. To add an activity, write a provider like `MediaActivity.qml` and list it in `main.qml`. |
| `controlcenter/` | The grid of tiles, its edit mode and its layout. |
| `theme/` | Every colour, font size, corner, distance and duration. |
| `island/` | What the island shows, how it moves there, and the settings. |
| `placement/` | Where the island is, and moving it. |
| `pill/`, `windows/` | The closed island, the bubble, their gestures and menu, and the windows they are drawn in. |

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

### Translations

The widget speaks English and Italian. German, Spanish and French are waiting in `po/drafts/`: these were written with a language model, and nobody who speaks the language has read them yet. If you do, reading one and correcting what sounds wrong is all it takes to get your language into the next version. You don't need to know how to program.

1. **Get the files**: on this page, choose *Code* and *Download ZIP*, or clone the repository.
2. **Open the translation**, for example `po/drafts/de.po`, with a translation editor such as Lokalize or Poedit. For a language that isn't there, copy `po/template.pot` to `po/drafts/<language>.po` first, for example `po/drafts/pl.po`.
3. **See it on screen.** This needs gettext and plasma-sdk, which every distribution with Plasma has. In the folder of the widget, run:

   ```bash
   scripts/translations.sh --try de
   ```

   A window called PlasmoidViewer opens, and with it a second island at the edge of the screen. Nothing is installed, and your own island stays as it is. Close the window to end it.
4. **Send it in**: as a pull request, or attach the file to a [new issue](https://github.com/manu028-727/kde-plasma-dynamic-island/issues/new) (GitHub only takes it as a `.zip`). Please say whether you have seen it on screen.

What to look at on screen:

- The control center (double-click the island), and there *Edit tiles* with *Add tiles* and *Presets*.
- The menu of the island (right-click it), a timer, and all pages of the settings.
- Small tiles have little room. Where a text has a shorter version, that is a text of its own, with a note such as "short for Notifications".

What to know about the texts:

- `%1` and `%2` stand for a number or a name. They have to stay, but may go to another place.
- Use the words that Plasma itself uses in your language, for example for "Do not disturb".
- `ddd d MMM` is how a date is written, as in "Mon 28 Dec". Put the parts in the order that is usual in your language.

After changing a text in a QML file, or a translation, run the script without anything else, and commit what it writes:

```bash
scripts/translations.sh
```

It brings all files in `po/` and `po/drafts/` up to date and compiles those in `po/`. Once somebody has read a draft on screen, move it from `po/drafts/` to `po/` and run the script: that makes it a part of the widget. JavaScript files have no access to the translations, so texts belong in QML files.

### Tests and releases

The QML tests can be run on a Plasma 6 system with `qmltestrunner`:

```bash
qmltestrunner -input tests
```

CI runs the Node tests, linting, and package validation on pushes and pull requests. It also runs the QML tests with the current Plasma, and once a week without a change here, because an update of Plasma can break something, too. Releases are built from `v*` tags; the numeric part of the tag must match `KPlugin.Version` in `metadata.json` (for example, `v0.5.0-beta` matches version `0.5.0`). Tags containing a suffix such as `-beta` are published as prereleases.

## Releases

See [CHANGELOG.md](CHANGELOG.md) for release notes.

## Roadmap

Planned next. Items are not guaranteed and may change; [PLAN.md](PLAN.md) has the details.

- **0.9.8 and 0.9.9** — buttons of your own, keeping the computer awake, screenshots, drives, and tiles for the computer itself. And new languages: German, Spanish and French are drafts that somebody has to read. See [Translations](#translations).
- **1.0** — the first release that isn't a beta, after a month of everyday use without a serious bug. Until then, reports from other setups help most: several monitors, touch screens, and screen readers. The island has been tried out with Orca, but not by somebody who depends on one.

## Credits

Reading the accent colour of the album art with a canvas, because `Kirigami.ImageColors` could crash Plasma, is an idea from [KDE Dynamic Island](https://github.com/eslam733/kde-dynamic-island) by Eslam Mohamed (GPL-2.0-or-later). So is hiding the island behind full-screen windows.

The wallpaper in the screenshots is "Altai" by Alesya Khoteeva ([CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)), from KDE's plasma-workspace-wallpapers, cropped and in one picture blurred.

## License

This project is licensed under the **GNU General Public License v3.0 or later** (GPL-3.0-or-later). The complete license text is available in [LICENSE](LICENSE) and on the [GNU website](https://www.gnu.org/licenses/gpl-3.0.html).

In practical terms, the GPL allows you to:

- Use the widget for any purpose, including personal or commercial use.
- Study how it works and modify the QML or other project files.
- Make and share copies of the original project.
- Share modified versions, including as part of another project.

If you distribute the original or a modified version, you must keep the GPL license and copyright notices, provide recipients with the corresponding source code (or a valid written offer for it), and license the distributed work under the GPL. You should also state clearly what you changed. The license does not require you to publish private modifications that you never distribute.

The software is provided **without warranty**, as described in the GPL. The license covers this project; KDE Plasma and any other software, services, media, or artwork that you use with the widget may have their own licenses and terms.
