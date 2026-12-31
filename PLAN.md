# Plan: from 0.7 to 1.0

Written after 0.6.0 and updated with 0.9.7 (31 December 2026). There are no dates: a version is released when its list is done.

| Version | What it is about |
| --- | --- |
| 0.7 | Notifications that work without Plasma's own widget, the bubble, a plain timer, all downloads, a sign for the camera. Done, see the [changelog](CHANGELOG.md). |
| 0.8.0 | Phones and computers from KDE Connect: battery, and a view for each. Done, see the [changelog](CHANGELOG.md). |
| 0.8.1 | What plays on another device is shown with that device, not in the pill. Done, see the [changelog](CHANGELOG.md). |
| 0.8.2 | Dropping files, links and text on the island to send them, also to a phone that isn't there yet. Done, see the [changelog](CHANGELOG.md). |
| 0.8.7 | More in every tile of the control center, and no title above them. Done, see the [changelog](CHANGELOG.md). |
| 0.9.0 | Accent colours, what the pill shows when idle, and settings in several pages. Done, see the [changelog](CHANGELOG.md). |
| 0.9.1 | A control center as high as its tiles, a new default and presets. Done, see the [changelog](CHANGELOG.md). |
| 0.9.2 | A guide for translators, drafts for three languages, and texts that fit. Done, see the [changelog](CHANGELOG.md). |
| 0.9.3 | A round of bug fixes. Done, see the [changelog](CHANGELOG.md). |
| 0.9.4 | Tried on every Plasma version from 6.2 to 6.8, with touch, two monitors and updates from older versions, and the last known gaps closed. Done, see the [changelog](CHANGELOG.md). |
| 0.9.5 | Swapping pill and bubble looks like it. Done, see the [changelog](CHANGELOG.md). |
| 0.9.6 | A new edit mode for the tiles: real tiles, real swapping, resizing at every edge, and nothing to save. Done, see the [changelog](CHANGELOG.md). |
| [0.9.7](#097-connecting) | Wi-Fi nearby, Bluetooth pairing, and no tile twice. Done, see the [changelog](CHANGELOG.md). |
| [0.9.8](#098-your-own-things) | A button of your own, keeping awake, night light, screenshots and recordings |
| [0.9.9](#099-your-computer) | Drives, the computer itself, and the brightness of several monitors |
| [A month of use](#a-month-of-use) | Only fixes for what turns up |
| [1.0.0](#100) | The same widget without the "beta" |

## Rules for every version

- Plasma 6 only, in plain QML and JavaScript. Nothing to compile.
- No network requests, no watching of folders, and nothing that runs regularly while the island is idle.
- No notification ever opens over a full-screen window, not even a critical one.
- An update never loses anything: position, settings and the arranged tiles stay as they were.
- Everything works with the keyboard and a screen reader, in English and Italian.
- What the system doesn't offer isn't shown, instead of showing a button that does nothing.
- Before a release: the [release checklist](RELEASE_CHECKLIST.md), a try on Plasma 6.2 as well as the current version, and the idle load compared with the version before.

## 0.9.7: connecting

Some tiles do the same. After 1.0, no tile goes any more, so they become one now. Whoever has the old one gets the new one in its place, with its size, also in saved presets.

- [x] **Network** instead of Wi-Fi and Network. A click on its symbol switches Wi-Fi, a click beside it opens the list.
- [x] Networks nearby in that list: a click connects, a new one asks for its password right there. It only searches while the list is open. One that wants a user name opens Plasma's own window for it, and hidden ones are in the system's settings.
- [x] **Bluetooth** instead of Bluetooth and Bluetooth Devices, in the same way.
- [x] Pairing in that list, which also searches only while it is open. A code is asked for by Plasma's own window, and a keyboard is paired in Plasma's window for new devices, the only one that shows the code to type.
- [x] **Batteries** instead of Battery Status and Battery %: also the mouse, the headphones and the phone.
- [x] **Timer** instead of Focus Timer and Timer. Both can still run at once.

## 0.9.8: your own things

- [ ] **A button of your own**, as many as you like: a page of System Settings, an application, or a command that you type, with a name and a symbol. The control center closes for pages and applications, and stays for commands.
- [ ] **Keep awake:** no sleep and no screen lock.
- [ ] **Night light:** pausing it. Where it isn't set up, its settings open.
- [ ] **Screenshot and recording:** an area, the screen, or a recording, with Spectacle.

## 0.9.9: your computer

- [ ] **Drives:** opening and removing them safely. The pill says briefly when one is plugged in, and there is a setting for that.
- [ ] **Computer:** processor, memory, graphics card, temperature, network and disk. Measured only while the control center is open.
- [ ] A slider for each monitor in **Brightness**, and extending or mirroring them.

## The way to 1.0

1.0 has no new features. It is a promise: the widget does what the README says, on the systems that the README names, and an update breaks nothing. Everything from 0.4 on was released within a few days, so what is missing most is time in everyday use.

### A month of use

It starts with 0.9.9, the last version with something new. A serious bug starts it again with the release that fixes it: a crash of Plasma, lost settings, or something in the way of other windows. Small fixes don't.

On real devices, by the maintainer:

- [ ] A second monitor: moving the island there, unplugging it, plugging it in again, restarting
- [ ] A laptop: closing the lid, its battery, an external monitor. Its graphics card, if it is from AMD or Intel, is one more that is known to work.
- [ ] Logging out, restarting and shutting down from the control center, once with an unsaved document open
- [ ] Bluetooth devices and sound outputs that are in the house

In a test environment:

- [ ] The beta of Plasma 6.9, which is due on 19 January 2027. The island uses parts of Plasma that may change with every version.
- [ ] The island in use for hours without a restart: memory and idle load stay where they were. Idle, that is about 0.02 seconds of processor time in 20 seconds.

What needs other people doesn't hold up 1.0. Until somebody reports it, the README says that it is unknown:

- A real touch screen ([issue 3](https://github.com/manu028-727/kde-plasma-dynamic-island/issues/3))
- A screen reader, used by somebody who depends on one
- German, Spanish and French, until somebody who speaks the language has read them on screen ([issue 2](https://github.com/manu028-727/kde-plasma-dynamic-island/issues/2)). They can come with any later version.

### 1.0.0

Ready when:

- [ ] The lists above are done, or written down in the README as limits.
- [ ] The month is over without a serious bug, and no report of one is open.

Then:

- [ ] The README names the Plasma versions that were tried, and has one list of limits instead of the section "Beta". Its pictures show the current look.
- [ ] "Beta" goes from the README's badge, the release tag and the KDE Store. A tag without a suffix makes it the latest release on GitHub.
- [ ] The changelog has a short summary for people who come from 0.3, before the island floated.

After that, 1.0.x only fixes something, and 1.1 can bring something new. Settings of 1.0 load in every 1.x, and each new Plasma version is tried while it is a beta.

## Not planned

- A light island that follows Plasma's light mode. The black pill is what makes it recognisable, and its colours are hard to read on white.
- Right-to-left languages, until somebody asks. Every view would have to be mirrored.
- A sign while the screen is shared or recorded. KWin doesn't mark its recordings in a way that Plasma's own monitor finds (tried with 6.8), and they look the same as the previews in the task bar.
- Incoming calls in the pill, and the mobile signal. KDE Connect only has them with Android, and nobody has offered to test that yet.
- Writing text messages. KDE Connect has its own application for that, and messages can be answered already.
- Finding downloads that an app doesn't announce. That would need watching folders.
- A third bubble, and a stopwatch
- Calendar, weather, lyrics, clipboard history, prayer times, health reminders, GitHub checks, Claude Code integration
- Plasma 5, X11 and GNOME
