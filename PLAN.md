# Plan: from 0.7 to 1.0

Written after 0.6.0 (29 December 2026), and expanded for 0.7 on the same day. Nothing in here is started. There are no dates: a version is released when its "Done when" list is true.

| Version | What it is about |
| --- | --- |
| [0.7.0](#070-notifications-you-can-rely-on) | Notifications that work without Plasma's own widget |
| [0.7.1](#071-two-things-at-once) | A second bubble, so two things show at once |
| [0.7.2](#072-more-to-show) | A plain timer, all downloads, and signs for the camera and a shared screen |
| [0.8](#08-the-phone) | Phone battery, and dropping a file on the island to send it |
| [0.9](#09-looks-and-languages) | Colours, what the pill shows when idle, more languages |
| [0.9.x](#from-09-to-10) | Only fixes and tests |
| [1.0](#from-09-to-10) | The first real release |

## Rules for every version

- Plasma 6 only, in plain QML and JavaScript. Nothing to compile.
- No network requests, no watching of folders, and nothing that runs regularly while the island is idle.
- An update never loses anything: position, settings and the arranged tiles stay as they were.
- Everything works with the keyboard and a screen reader, in English and Italian.
- What the system doesn't offer isn't shown, instead of showing a button that does nothing.
- Before a release: the [release checklist](RELEASE_CHECKLIST.md), a try on Plasma 6.2 as well as the current version, and the idle load compared with the version before.

## 0.7

Three releases, each useful on its own. Notifications come first, because they have real gaps today, and because the bubble has to know what stays in the pill and what doesn't.

## 0.7.0: Notifications you can rely on

For somebody who has switched off Plasma's notification widget, the island is the only place where a message shows up. It wasn't built for that: Plasma's pop-up does some work that the island doesn't take over yet.

### What is missing today

Tried with Plasma 6.8, without Plasma's own widget and with eleven notifications at once:

- The pill keeps showing the last message until it is dismissed.
- Only the last one was ever shown. A critical one among them was never seen.
- Only the newest eight are kept, so the critical one was missing from the list, too.
- None of them was ended, not even one that asked to be gone after three seconds. An app that waits for that keeps waiting.

And from Plasma's source, what only its own pop-up does:

- playing the sound that an app sends along
- following Plasma's notification settings for each app: no pop-up, not in the history, allowed during "Do not disturb"
- adding new apps to those settings
- bringing the app's window to the front on a click, if the notification offers nothing to open

### How it behaves

- A notification opens the island when it arrives, for as long as Plasma's settings or the app say. Then it leaves the pill, and whatever was there before comes back.
- It stays in the notification tile of the control center until it is dismissed there, however many there are.
- Only a critical one stays in the pill until it is dismissed.
- What an app marks as brief, such as "volume changed", isn't kept at all. Low priority follows Plasma's settings.
- Several at once take turns, up to three. With more, the island says "8 new notifications", and a click opens the list. A critical one always comes first.
- While the pointer is on it, it stays open. While a reply is being typed, the others wait.
- If the control center is open, a new one goes straight into the list.
- What arrives during a full-screen window or "Do not disturb" goes into the list. Afterwards, the island says once how many there were.
- A small dot on the pill says that something is unread. It goes away when the list is opened, and a setting turns it off.
- The list is grouped by app, with the unread ones first. A group can be dismissed as a whole.

### Steps

1. **Who is in charge?** If Plasma's own widget is there, it goes on doing its work, or sounds would play twice and pop-ups would end too early. Try first whether the island can see that by itself. If not, it becomes a setting.
2. **The rules** in plain JavaScript, with tests first: what is shown, for how long, in which order, and what is kept.
3. **Ending them properly**, so that apps hear about it and buttons in the list still work.
4. **Sound, Plasma's settings for each app, and the click that brings the app to the front.**
5. **The list:** no limit of eight, groups, unread.
6. **The summary** after full screen and "Do not disturb", and the dot.

### Done when

- The same eleven notifications are all in the list, the critical one was seen, and each app has been told what happened to its own.
- With Plasma's widget switched on, nothing sounds or shows twice, and its pop-ups last as long as before.
- Every setting on Plasma's notification page does the same as without the island.
- A thousand notifications don't make the island slow.

## 0.7.1: Two things at once

Today the pill shows one thing, the most important one. If music plays during a focus timer, the music is out of sight.

### How it behaves

- The pill splits in two, as in the logo: a small round bubble comes out of it, as high as the pill. When one of the two ends, the bubble slides back in.
- What has a text goes into the pill, and what a ring can show goes into the bubble:

  | Going on | Pill | Bubble |
  | --- | --- | --- |
  | Music and a timer | Song title | Ring with the minutes left |
  | Music and a download | Song title | Ring with its progress |
  | Download and a timer | File name | Ring with the minutes left |
  | Critical message and music | The message | Album cover |

- Only things that last get a bubble. Volume, brightness, alerts, the keyboard layout and normal notifications use the pill for a moment, and the bubble stays as it is meanwhile.
- Never more than two. A third thing waits.
- A click on the bubble opens what it shows. It grows out of the bubble and goes back into it.
- While one of the two is open, the other stays next to it as a bubble. A click switches between them.
- A middle click on the bubble pauses the music or the timer. A swipe hides the bubble until something new happens. "Swap" is in the right-click menu.
- The pill stays exactly where it was put. The bubble is on its right, or on its left if there is no room.
- Holding and dragging either of them moves both.
- Settings: the bubble on or off, what may appear in it, and its side.

### Steps

1. **Choosing.** `ActivityController` finds both activities. `ActivityProvider` says whether it lasts and whether a ring is enough. This is plain logic, so its tests come first.
2. **The window.** The bubble gets a window of its own, exactly as large as the bubble, so that clicks in the gap reach the window below. It uses `FloatingWindow`, like the pill.
3. **Place.** `IslandPlacement.js` works out the side and keeps both on the screen, also with fractional scaling and next to panels.
4. **Splitting.** The movement is drawn in one of the stage windows, like the pill when it changes its width. The two small windows take over once it is done.
5. **Opening and switching.** `IslandState` lets a view start from the bubble instead of the pill.
6. **Moving.** `DragWindow` carries both.
7. **Everything around it:** full screen, "hide when idle", island size, no animations, its name for screen readers, the settings, translations.

### What could go wrong

- Two windows may not move in the same frame on Wayland. If that is visible while the pill changes its width, the bubble waits until the pill has settled.
- Things that swap places too often are worse than one pill. The two only swap when something new starts or when the user asks for it.

### Done when

- Every row of the table shows both, and both can be opened.
- A click between the two reaches the window below.
- Starting and ending things quickly leaves no empty bubble behind.
- With only one thing going on, the island looks and costs the same as before.

The new logo goes to the KDE Store with this release, because it shows the pill splitting.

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
