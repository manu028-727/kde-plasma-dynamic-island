# Plan: from 0.7 to 1.0

Written after 0.6.0 and updated with 0.7.2 (29 December 2026). There are no dates: a version is released when its "Done when" list is true.

| Version | What it is about |
| --- | --- |
| 0.7 | Notifications that work without Plasma's own widget, the bubble, a plain timer, all downloads, a sign for the camera. Done, see the [changelog](CHANGELOG.md). |
| [0.8.0](#080-your-devices-at-a-glance) | Phones and computers from KDE Connect: battery, and sending from the island |
| [0.8.1](#081-drop-to-send) | Dropping a file on the island to send it, also to a phone that isn't there yet |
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

## 0.8

Both releases use KDE Connect, which has to be installed and paired. Without it, nothing of this is shown.

It is about every device that KDE Connect knows, not only phones. Another computer is there all the time and can do a lot. An iPhone can do much less, and only while its app is open on the screen: iOS doesn't let it run in the background. So the island must never look broken just because a phone isn't there.

| | Android | iPhone | Another computer |
| --- | --- | --- | --- |
| Battery and charging | yes | while the app is open | yes, if it has one |
| Files, links and text to it | yes | while the app is open | yes |
| Clipboard to it | yes | while the app is open | yes |
| Ring it | yes | not certain: the app gets the request, but no sound was found in its source | yes |
| Its files | yes | no | no |
| Commands that were set up there | no | no | yes |

## 0.8.0: Your devices at a glance

### What is new

- **Battery** for each device in the KDE Connect tile, with a sign while it charges.
- **The last known state.** When a device goes away, the tile says "62% at 14:05" instead of nothing. For an iPhone that is the normal case.
- **A view for each device.** A click on it opens a large battery ring and what can be done with it, only what that device really supports:
  - send a file, with a file dialog
  - send the clipboard: only what is in it at that moment, the island keeps no history
  - ring it, or open its files
  - run a command that was set up on another computer
- **A phone that isn't there says what to do:** "Open KDE Connect on the phone", instead of buttons that do nothing.
- **Changes show at once.** Today the island starts a program every 30 seconds while the control center is open. KDE Connect's own QML module tells by itself when something changes. The program stays as the fallback where that module is missing.

### Steps

1. **The devices from KDE Connect's module** instead of the command line, with the same tile as before.
2. **Battery and the last known state**, saved so that it survives a restart.
3. **The view**, which asks each device what it supports.
4. **Sending** with KDE Connect's own functions. It seems to report transfers to Plasma, so they should be in the list of downloads by themselves. Check that with a real device.

A low battery needs nothing: KDE Connect sends a notification for that, and the island shows it.

### Done when

- The battery agrees with the device, also after it was away.
- A device that disappears while its view is open leads to a message, not to silence.
- A file sent from the view arrives, with progress in the island.
- With an iPhone, no button is offered that can't work.

## 0.8.1: Drop to send

### How it behaves

- Hold a file over the pill for a moment, and it opens: "Send to My phone". With several devices, there is one field for each. Links and text can be dropped, too.
- It only opens after a short moment and closes when the file leaves, so nothing happens on the way to another window.
- **A phone that isn't there is offered as well.** The island keeps the file waiting, says "Open KDE Connect on the phone", and sends it as soon as the phone appears. Waiting shows in the pill or the bubble, can be cancelled, and ends by itself after ten minutes.
- Nothing opens over a full-screen window.

### What is known already

Tried on Wayland: the pill gets files that are dragged over it, and the drag survives when the island opens under it. Reading the address of the file couldn't be tried, because the test session doesn't pass it on between any two windows. X11 hasn't been tried.

### Done when

- One file, several files, a link and a text arrive on a real phone and on another computer.
- A file for an iPhone whose app is closed arrives once the app is opened.
- What can't be sent is said clearly, and the file is never touched.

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

- A sign while the screen is shared or recorded. KWin doesn't mark its recordings in a way that Plasma's own monitor finds (tried with 6.8), and they look the same as the previews in the task bar.
- Incoming calls in the pill, and the mobile signal. KDE Connect only has them with Android, and nobody has offered to test that yet.
- Writing text messages. KDE Connect has its own application for that, and messages can be answered already.
- Joining new Wi-Fi networks. Plasma does that well, and the tile opens its settings.
- Finding downloads that an app doesn't announce. That would need watching folders.
- A third bubble, and a stopwatch
- Calendar, weather, lyrics, clipboard history, prayer times, health reminders, GitHub checks, Claude Code integration
- Plasma 5 and GNOME
