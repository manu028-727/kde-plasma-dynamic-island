# Plan: from 0.7 to 1.0

Written after 0.6.0 and updated with 0.9.3 (30 December 2026). There are no dates: a version is released when its "Done when" list is true.

| Version | What it is about |
| --- | --- |
| 0.7 | Notifications that work without Plasma's own widget, the bubble, a plain timer, all downloads, a sign for the camera. Done, see the [changelog](CHANGELOG.md). |
| 0.8.0 | Phones and computers from KDE Connect: battery, and a view for each. Done, see the [changelog](CHANGELOG.md). |
| 0.8.1 | What plays on another device is shown with that device, not in the pill. Done, see the [changelog](CHANGELOG.md). |
| 0.8.2 | Dropping files, links and text on the island to send them, also to a phone that isn't there yet. Done, see the [changelog](CHANGELOG.md). |
| 0.8.7 | More in every tile of the control center, and no title above them. Done, see the [changelog](CHANGELOG.md). |
| [0.9.0](#090-colours-the-idle-pill-and-settings) | Accent colours, what the pill shows when idle, and settings in several pages. Done, see the [changelog](CHANGELOG.md). |
| [0.9.1](#091-the-control-center) | A control center as high as its tiles, a new default and presets. Done, see the [changelog](CHANGELOG.md). |
| [0.9.2](#092-languages) | A guide for translators, drafts for three languages, and texts that fit. Done, see the [changelog](CHANGELOG.md). |
| [after that](#from-09-to-10) | Only fixes and tests |
| [1.0](#from-09-to-10) | The first real release |

## Rules for every version

- Plasma 6 only, in plain QML and JavaScript. Nothing to compile.
- No network requests, no watching of folders, and nothing that runs regularly while the island is idle.
- No notification ever opens over a full-screen window, not even a critical one.
- An update never loses anything: position, settings and the arranged tiles stay as they were.
- Everything works with the keyboard and a screen reader, in English and Italian.
- What the system doesn't offer isn't shown, instead of showing a button that does nothing.
- Before a release: the [release checklist](RELEASE_CHECKLIST.md), a try on Plasma 6.2 as well as the current version, and the idle load compared with the version before.

## 0.9: Looks and languages

Three releases. Somebody who updates and changes nothing sees two differences: the pill is black while nothing is going on, and with 0.9.1 the control center gets taller.

### 0.9.0: Colours, the idle pill and settings

- **Accent colour:** the island's own blue as today, Plasma's accent colour, or one that you choose. One that is too dark to read on black is made lighter.
- **Accent from the music:** optionally, the whole island takes the colour of the cover while the pill has a song.
- Yellow and red keep their meaning, attention and trouble, also with a red or yellow accent.
- **What the pill does when nothing is going on:** it is black and shows one or two things that you choose, such as the time, the date or a battery, while the pointer is on it. That is the default. It can also always show them, always be black, or be out of sight.
- **The settings** get several pages: Island, Looks, Pill and bubble, Notifications, Control center. All of them keep what was set.
- **Its symbol in the widget list:** Plasma only takes symbols from the icon theme there, so a better one from the system replaces the play symbol.

### 0.9.1: The control center

- **A control center as high as its tiles**, up to a share of the screen that can be set. This is on by default.
- **A new default** that fits on the screen, with small tiles that open their whole list in the island.
- **Presets:** three layouts that come with the island, and own ones with a name.
- Rows of a list, such as dismissed notifications, slide away instead of vanishing at once.

### 0.9.2: Languages

- The README's [guide for translators](README.md#translations) also explains how to see a translation on screen, and how to send it in.
- Drafts for German, Spanish and French, for somebody to proofread. They are not part of the widget until somebody who speaks the language has read them on screen.
- Try a long language, so that nothing is cut off.

### Done when

- Every accent colour is readable, with album covers of any colour as well. A test checks that, not the eye.
- Settings, positions and layouts of 0.8 are kept.

## From 0.9 to 1.0

After 0.9.2 there are no new features until 1.0. Each further 0.9 release only fixes something.

### Still unknown today

Never tried on real hardware or by somebody who needs it:

- [ ] X11. If it can't be made to work well, the README says that only Wayland is supported.
- [ ] A second monitor: moving the island there, unplugging it, different scales
- [ ] A touch screen
- [ ] AMD and Intel graphics
- [ ] Plasma 6.1, 6.5 and 6.7
- [ ] A screen reader, used by somebody who depends on one
- [ ] The guide for translators: whether it is enough for one person to add a language without asking
- [ ] Replying, Bluetooth devices, sound outputs and jumping in a song with many different apps and devices

### Known gaps

- [ ] With Plasma 6.2 and 6.3, the buttons of a notification only work until Plasma's own pop-up is gone. The README says so; look once more for a way around it.
- [ ] If the widget is removed by a script instead of by hand, Plasma's volume pop-ups stay switched off.
- [ ] The widget can be installed on Plasma 6.0, where the volume, the brightness, the battery and Bluetooth devices are missing. The README asks for 6.2, so the package should ask for it, too.

### 1.0 is ready when

- [ ] Both lists above are done, or written down in the README as limits.
- [ ] There is no open report of something that crashes Plasma, loses settings or gets in the way of other windows.
- [ ] The last 0.9.x release has been in everyday use for a month, by more than one person, without a serious bug.
- [ ] Layouts, positions and settings saved with 0.4 to 0.9 still load.
- [ ] An idle island costs no more than in 0.6: about 0.02 seconds of processor time in 20 seconds.
- [ ] The README names the Plasma versions that are supported, and each of them has been tried.

Then the "beta" label goes, in the README, the release tag and the KDE Store.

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
- Plasma 5 and GNOME
