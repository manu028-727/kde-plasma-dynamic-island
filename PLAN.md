# Plan: from 0.7 to 1.0

Written after 0.6.0 and updated with 0.9.3 (30 December 2026). There are no dates: a version is released when its list is done.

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
| [0.9.4](#094-every-system-it-says-it-supports) | Tried on every Plasma version it supports, with touch and two monitors, and the last known gaps |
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

## The way to 1.0

1.0 has no new features. It is a promise: the widget does what the README says, on the systems that the README names, and an update breaks nothing. Everything from 0.4 to 0.9.3 was released within three days, so what is missing most is time in everyday use.

### 0.9.4: Every system it says it supports

**Plasma versions**

- [ ] The package asks for Plasma 6.2, as the README does. With 6.0 and 6.1, Plasma then says that the widget needs a newer version, instead of showing one with parts missing.
- [ ] The same tests with the final code on Plasma 6.2, 6.3, 6.4, 6.5, 6.6, 6.7 and 6.8. So far 6.5 and 6.7 were never tried, and 6.3 and 6.4 not since 0.7 began.
- [ ] CI also runs the QML tests, on a system with the current Plasma, and once a week without a change here. That way an update of Plasma that breaks something is noticed.

**Setups**

- [ ] The README says that the island is made for Wayland, and that X11 isn't supported. Plasma itself has no X11 session any more since 6.8.
- [ ] Touch, with a pretend finger: opening, closing, moving, swiping, sliders, arranging tiles. What needs a right click or a resting pointer today gets another way or is written down.
- [ ] Two monitors with different scales: dragging the island across, a panel on each, unplugging the one with the island, and plugging it in again.

**Updates and removal**

- [ ] Settings, positions and layouts saved by 0.4, 0.5, 0.6, 0.7 and 0.8 are loaded by the new version, tried with the real old packages. All their settings still exist with the same type; this is about what is stored in them.
- [ ] Removing the widget, undoing that, and uninstalling it from the widget list while it is in use. Nothing of Plasma may stay switched off.

**Known gaps**

- [ ] With Plasma 6.2 and 6.3, the buttons of a notification only work until Plasma's own pop-up is gone. One more look for a way around it. Otherwise it stays in the README.
- [ ] If the widget is removed by a script, Plasma's volume pop-ups stay switched off. The widget isn't told about that, so the README gets the command that puts them back.

**Reports**

- [ ] A form for new issues that asks for what is always needed: versions of Plasma and the island, monitors and scale, graphics card, what happened, and the lines from the log.

### A month of use

It starts with 0.9.4. A serious bug starts it again with the release that fixes it: a crash of Plasma, lost settings, or something in the way of other windows. Small fixes don't.

On real devices, by the maintainer:

- [ ] A second monitor: moving the island there, unplugging it, plugging it in again, restarting
- [ ] A laptop: closing the lid, its battery, an external monitor. Its graphics card, if it is from AMD or Intel, is one more that is known to work.
- [ ] Logging out, restarting and shutting down from the control center, once with an unsaved document open
- [ ] Bluetooth devices and sound outputs that are in the house

In a test environment:

- [ ] The beta of Plasma 6.9, which is due on 19 January 2027. The island uses parts of Plasma that may change with every version.
- [ ] The island in use for hours without a restart: memory and idle load stay where they were. Idle, that is about 0.02 seconds of processor time in 20 seconds.

What needs other people doesn't hold up 1.0. Until somebody reports it, the README says that it is unknown:

- A real touch screen
- A screen reader, used by somebody who depends on one
- German, Spanish and French, until somebody who speaks the language has read them on screen. They can come with any later version.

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
- Joining new Wi-Fi networks. Plasma does that well, and the tile opens its settings.
- Finding downloads that an app doesn't announce. That would need watching folders.
- A third bubble, and a stopwatch
- Calendar, weather, lyrics, clipboard history, prayer times, health reminders, GitHub checks, Claude Code integration
- Plasma 5, X11 and GNOME
