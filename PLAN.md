# Plan: from 0.7 to 1.0

Written after 0.6.0 and updated with 0.7.1 (29 December 2026). There are no dates: a version is released when its "Done when" list is true.

| Version | What it is about |
| --- | --- |
| 0.7.0 | Notifications that work without Plasma's own widget. Done, see the [changelog](CHANGELOG.md). |
| 0.7.1 | A second bubble, so two things show at once. Done. |
| [0.7.2](#072-more-to-show) | A plain timer, all downloads, and signs for the camera and a shared screen |
| [0.8](#08-the-phone) | Phone battery, and dropping a file on the island to send it |
| [0.9](#09-looks-and-languages) | Colours, what the pill shows when idle, more languages |
| [0.9.x](#from-09-to-10) | Only fixes and tests |
| [1.0](#from-09-to-10) | The first real release |

## Rules for every version

- Plasma 6 only, in plain QML and JavaScript. Nothing to compile.
- No network requests, no watching of folders, and nothing that runs regularly while the island is idle.
- No notification ever opens over a full-screen window, not even a critical one.
- An update never loses anything: position, settings and the arranged tiles stay as they were.
- Everything works with the keyboard and a screen reader, in English and Italian.
- What the system doesn't offer isn't shown, instead of showing a button that does nothing.
- Before a release: the [release checklist](RELEASE_CHECKLIST.md), a try on Plasma 6.2 as well as the current version, and the idle load compared with the version before.

## 0.7

Three releases, each useful on its own. 0.7.0 with the notifications and 0.7.1 with the bubble are done.

## 0.7.2: More to show

- **A plain timer** next to the focus timer: 5, 10, 15 or 30 minutes, or any other time. Both can run at once, and both survive a restart.
- **All downloads and copies.** The island only shows the newest one today. The ring shows all of them together, and the open view lists each with pause and cancel.
- **A sign while the camera is in use**, like the one for the microphone. Plasma reports it by itself, so nothing runs in the background.
- **A sign while the screen is shared or recorded.** Plasma has a place for this, too. Try first whether it is reliable; if not, it is left out.

### Done when

- Two timers that end in the same minute are both noticed.
- Three copies, one of them paused and one cancelled, leave the right progress in the ring.
- The camera sign appears and disappears together with Plasma's own.

## 0.8: The phone

Uses KDE Connect, which has to be installed and paired. Without it, nothing of this is shown.

### What is new

- **Phone battery** in the KDE Connect tile, with a sign while it charges.
- **An alert when the phone's battery is low**, like the one for the computer. Once per discharge, and it can be turned off.
- **Drop a file on the island to send it.** While a file is held over the pill, it opens and says "Send to My phone". With several devices in reach, it shows one field for each. Links and text can be dropped, too.
- **Send the clipboard**, as a button next to the ones a device already has. Only what is in it at that moment; the island keeps no history.

### Steps

1. **Try dropping first**, before anything is built on it: does the pill's window get files that are dragged over it, on Wayland and X11, and does the drag survive when the island opens under it? If not, the drop goes to the KDE Connect tile instead.
2. **Battery.** KDE Connect's QML module has it and tells when it changes, so nothing has to be asked regularly. Older versions of KDE Connect may not have it; then the tile stays as it is today.
3. **Sending**, through KDE Connect's own share function. Check whether it reports progress. If it doesn't, the island only says "Sent to My phone" once KDE Connect has taken the file, and doesn't pretend to know more.
4. **The low battery alert**, in `Alerts`.
5. **The clipboard button**, only if the device supports it.

### What could go wrong

- The device can go out of reach during the drag. The island has to say that it wasn't sent.
- Holding a file over the island by accident, on the way to another window, must not send or cover anything. It only opens after a short moment and closes when the file leaves.

### Done when

- One file, several files, a link and a text arrive on a real phone.
- A device that disappears leads to a message, not to silence.
- The battery agrees with the phone, also after it reconnects.

## 0.9: Looks and languages

### Looks

- **Accent colour:** the island's own blue as today, Plasma's accent colour, or one that you choose.
- **Colour of the island:** black as today, or following Plasma's light and dark. Every text has to stay readable on it, which is checked by a test, not by eye.
- **What the pill shows when nothing is going on:** time, date, battery, or any two of them.
- **The settings page** gets groups, because it has grown with every version.
- **Its own symbol in Plasma:** the widget list shows a play symbol instead of the island's logo. Check whether a widget can bring its own icon; if not, pick a better one from the system.

### Languages

- The README's [guide for translators](README.md#translations) also explains how to see a translation on screen, and how to send it in.
- More languages as people offer them. A language is only added once somebody who speaks it has read it on screen.
- Try a long language and a right-to-left one, so that nothing is cut off or on the wrong side.

### Done when

- Every combination of the new colours is readable, with album covers of any colour as well.
- Somebody who updates and changes nothing sees no difference.
- The guide was enough for one person to add a language without asking.

## From 0.9 to 1.0

After 0.9 there are no new features until 1.0. Each 0.9.x release only fixes something.

### Still unknown today

Never tried on real hardware or by somebody who needs it:

- [ ] X11. If it can't be made to work well, the README says that only Wayland is supported.
- [ ] A second monitor: moving the island there, unplugging it, different scales
- [ ] A touch screen
- [ ] AMD and Intel graphics
- [ ] Plasma 6.1, 6.5 and 6.7
- [ ] A screen reader, used by somebody who depends on one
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

- Joining new Wi-Fi networks. Plasma does that well, and the tile opens its settings.
- Finding downloads that an app doesn't announce. That would need watching folders.
- A third bubble, and a stopwatch
- Calendar, weather, lyrics, clipboard history, prayer times, health reminders, GitHub checks, Claude Code integration
- Plasma 5 and GNOME
