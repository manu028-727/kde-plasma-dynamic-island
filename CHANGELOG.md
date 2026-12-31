# Changelog

All notable user-facing changes should be documented here.

## Unreleased

### Fixed

- A timer that goes on after a restart of Plasma could show a minute too much for a moment, if the clock had been set back meanwhile.

## 0.9.7

Connecting to things from the control center, and no two tiles for the same any more.

### New

- **Wi-Fi networks nearby** in the list of the network tile. A click connects. A new network asks for its password right there, with an eye to see what you type, and asks again if it was wrong. One that wants a user name opens Plasma's window for that.
- **Pair Bluetooth devices** in the list of the Bluetooth tile: the magnifying glass shows what is nearby, and a click pairs and connects it. Codes are asked for by Plasma's own window. For a keyboard, Plasma's window for new devices opens, because it shows the code that has to be typed.
- **Right-click** a network or a device to forget it.
- **The symbol of these two tiles is a switch** for Wi-Fi and Bluetooth. A click beside it opens the list.
- **The battery tile knows more than the computer:** also the mouse, the keyboard, headphones, the phone, and whatever else has a battery. On a computer without one it shows the one that is empty first.
- **Lists that open from a tile scroll**, with the wheel, a touchpad, a finger or the keyboard. Before, they had pages.

### Changed

- **No tile twice:** Wi-Fi is a part of Network, the Bluetooth switch of Bluetooth, Battery % of Batteries, and Focus Timer of Timer. If you had one of them, the new one is in its place, with its size, also in your presets. If you had both, the one that shows less is gone.
- **One tile for both timers:** it offers the usual times as well as work and breaks. Both can still run at once, then a button changes between them.
- The search for networks and devices only runs while you look at the list.

### Fixed

- Without a connection, the network tile could say that it was connected to `virbr0` or `docker0`, the inner network of virtual machines and containers.

## 0.9.6

A new edit mode for the tiles of the control center.

### New

- **The tiles stay as they are while you arrange them.** Before, they turned into boxes with names, and only after saving one could see what a size looks like. Nothing moves when it begins, and a slim bar takes the place of the button below them.
- **The tile itself follows the pointer**, and the others make room at once. A large one gets smaller in the hand, so that one sees where it goes. Near the edge, the page moves along.
- **Resize a tile at its left, right or lower edge**, not only at one corner. While you pull, it shows its size and what it will look like. A tile in the last columns grows to the left.
- **Ready-made sizes:** a click on a tile offers those in which it shows something else.
- **A page for adding tiles** instead of a list of names, with a word on what each of them does. Click one, or drag it out to where you want it.
- **Undo**, also with Ctrl+Z, takes back every change until the island closes.
- A right click on a tile can hide it, or offer its sizes, without the edit mode.
- With a finger: a tap chooses a tile, resting on it picks it up, and moving at once scrolls.

### Changed

- **Every change counts right away.** There is no saving any more. Before, Esc, a click beside the island and even one on its own edge threw all of them away without a question.
- The button for the default layout is gone: the first preset, Essentials, is the default.
- A row without any tile closes by itself. A gap in a row stays.

### Fixed

- **Dropping a tile on another one changes their places**, as the README has always said. Mostly, the other one ended up a row further down, and left a hole.
- With the island at the bottom of the screen, the second click of a double-click landed on what had just opened, for example on the button that pauses the music.

## 0.9.5

### Changed

- **Swapping pill and bubble looks like it:** the bubble slides back into the pill and its picture runs to the other end, while the picture of the pill passes behind it and comes out as the new bubble. Before, both faded into each other where they were.

## 0.9.4

The first step to 1.0: tried on every version of Plasma from 6.2 to 6.8, with a finger instead of a mouse, on two monitors with different scales, and as an update from 0.4, 0.5, 0.6, 0.7, 0.8 and 0.9.

### New

- **With a touch screen, hold the pill or the bubble and let go** to open its menu. Until now it needed a right click.
- **A form for reporting problems** on GitHub, which asks for what is needed to find them.

### Fixed

- **Scrolling the control center with a finger changed the volume**, the brightness or the place in the song, if the finger came down on a wide slider. Now the slider waits until the finger moves along it.
- **With Plasma 6.3, the list of notifications was upside down:** the oldest was on top, and a pile showed its oldest message. Several downloads were in the wrong order as well.
- With Plasma 6.2, the pop-ups for volume and brightness stayed switched off if a script removed the widget while the island replaced them.
- The island no longer depends on `plasma5support`, a part of Plasma that was made for the move from version 5 and may go one day. Without it, only the network details, the sound of the timers and a few other things are missing, instead of the whole island.

### Changed

- X11 isn't supported. The island is made for Wayland, and Plasma itself has no X11 session any more since 6.8.

## 0.9.3

A round of bug fixes, after reading the code again and letting a script use the island at random for a long time.

### Fixed

- **A message pushed away while another one waited** was followed by an empty "Notification" instead of that one.
- **A message could come in pushed aside**, faded or hardly visible, if the one before it was closed in the middle of a swipe.
- **A song or a message could load a picture from the Internet.** Titles and names that look like HTML were drawn as such, in the island and in its tooltips. A web page that plays something could use that to notice that its title is seen. Now everything that comes from elsewhere is plain text, and a message can't name a picture on the Internet either. Covers are still loaded from where the player says.
- **An island that had opened by itself could stay open for good**, if the pointer was on the bubble when its time was over.
- **The devices of KDE Connect come back** after its service has been started anew, for example with an update. Before, they were gone until Plasma was restarted.
- When one message follows another, the old one fades out and the new one in, instead of changing from one moment to the next.
- Closing one message while others waited opened the next one in the middle of that. It could also begin to open just when a window went full screen.
- A button for a page of the system's settings did nothing while that page was still open behind other windows. Now it comes to the front.
- "Could not connect" stayed with a Bluetooth device or a VPN, even after it had been connected in the meantime. It goes when the island closes.
- Scrolling in one of the lists changed the volume.
- "Error in <stdin>" lost its last word: only what is really a tag is taken out of a message.
- A live stream without an end was shown with a length of thousands of years.
- The right-click menu of the notifications showed an application like "AT&T" as "ATT".
- A saved timer never runs longer than it was set, also if the clock of the computer has been set back.
- The sound tile says "No output" if there is none, instead of nothing.

## 0.9.2

Texts that fit, and a way in for more languages.

### New

- **German, Spanish and French are waiting to be proofread.** They are drafts, made with a language model, and not part of the widget yet: that takes somebody who speaks the language and has read them on screen.
- **The guide for translators** in the README explains how to correct a translation, see it on screen with one command, and send it in, without knowing how to program.

### Changed

- **Texts on small tiles are no longer cut off.** Where there is no room for a text, a tile uses a shorter one or makes it a little smaller, for example for "Brightness", "Microphone", "Network" and "Notifications". The headings of narrow tiles have more room. Some of these no longer have their button beside the heading; it is in the right-click menu.
- The view of a phone or computer, the buttons of a timer that is over, and the message about something that can't be sent get wider if their texts need it.
- In a narrow tile, the name of the sender comes before the time.

### Fixed

- "1 new" and "2 new" are now two texts for languages where they differ. In Italian, it said "1 nuove".

## 0.9.1

A control center that fits, and presets for its tiles.

### New

- **Presets:** in the edit mode, the tray has a second tab with layouts to choose from, each with a small map. Three come with the island: Essentials, Quick buttons and Devices. Save your own with a name, and rename, replace or remove them with a right click, or with F2 and Delete. A click on one shows it, and it only counts once you save.
- **Small tiles open their list** in the island: network, Bluetooth, app volumes, notifications and KDE Connect, and the sound outputs if there are more than two. An arrow leads back. Before, most of them opened System Settings or another application.
- The view of a device has an arrow that leads back as well.

### Changed

- **The control center is as high as its tiles**, up to 80 % of the screen. A setting changes that. With few tiles it gets small, and with many there is less to scroll. While you edit the tiles, it keeps its size.
- **A new default layout** that needs less than half the room of the old one, and has what is wanted every day. Whoever has not arranged the tiles gets it with this update; layouts of your own stay as they are.
- Dismissed notifications slide out and the others move up, instead of vanishing at once. New ones fade in. The lists for Bluetooth, KDE Connect, the network and app volumes move in the same way.
- Connecting a Bluetooth device from its list no longer covers the list with a message.

### Fixed

- Going back to the default layout and saving it stored the default of that day. It is the default again, also for whoever did that earlier.
- With the keyboard: "Edit tiles" was the first stop of the Tab key instead of the last, the focus was lost after Esc in the edit mode, and lists lost it when a row came or went.
- A slider of the app volumes was interrupted when another application started or stopped to play.

## 0.9.0

Your colours, and a pill that is quiet when nothing is going on.

### New

- **Accent colour:** the island's own blue, the accent colour of the desktop, or one that you pick. A colour that is too dark to be read on black is made brighter. With a yellow, orange or red one, batteries and progress bars turn white, because these colours mean attention and trouble there.
- **Accent from the music:** if you like, the whole island takes the colour of the cover while there is a song, and fades into the next one.
- **When nothing is going on**, you decide what the pill does: it is black and shows something while the pointer is on it, always shows it, is always black, or is out of sight. For the left and the right side there is the time, the date, the day as a ring with the hands of a clock, the battery of the computer, a phone or the headphones, the volume, the keyboard layout, and your picture.
- The settings show a preview of the colour and of the pill.

### Changed

- The pill is now black while nothing is going on, and shows the time with the battery or the date once the pointer is on it. To always see it as before, choose **Always shows it** in the settings, under **Pill and bubble**. New notifications, the microphone and the camera still have their signs on a black pill.
- The settings have five pages instead of one long one: Island, Looks, Pill and bubble, Notifications, and Control center. Everything you have set stays as it is.
- The widget has a new symbol in Plasma's widget list.

## 0.8.7

More in every tile, and more room for them.

### New

- **User and power:** lock and sleep have buttons of their own, and log out, restart and shut down too when the tile is three rows high. It shows the full name, if there is one, and how long the computer has been on. The menu can also switch the user and open the user settings.
- **Right-click a tile** for what its small buttons do, and to edit the tiles. That also works for small tiles, which have no room for buttons, and with the menu key.
- **Network:** a list of the connections, with the VPNs that are set up. A click connects or disconnects one. Wi-Fi can be switched on and off from here.
- **Settings:** a larger tile has shortcuts to the display, sound, network, Bluetooth, appearance, power and notification settings, and to those of the island.
- **Timers and power mode:** larger tiles have buttons for the usual times and for each mode.
- **Media:** the progress bar is also there when the tile is two rows high, and the tile has a little of the cover's colour.
- **Notifications:** each one says when it came. With room to spare, there are two lines of its text.
- **KDE Connect:** play and pause what is playing on a device, right in the list.
- **Battery:** how long it lasts, or takes to be full.
- Bluetooth devices and sound outputs have a symbol for what they are, and a ring for the battery. App volumes have the icon of the app.
- The volume and brightness sliders show their value, also when they are small. A click on the symbol mutes.

### Changed

- The control center has no title any more, so there is more room for the tiles. A setting brings it back, and the pencil with it. Without it, **Edit tiles** is below the last tile and in the right-click menu, and a button says when there are new notifications further down.
- Restart, shut down and log out go through Plasma: it asks first, unless that is switched off in its settings, and applications can save. Before, restart and shut down happened at once.
- What the computer can't do, such as hibernating, is no longer in the menu.
- Wide tiles that are only one or two rows high say what they are, instead of showing only a symbol.
- The network tile keeps itself up to date and has no refresh button any more.

### Fixed

- Scrolling through the control center changed the volume, the brightness or the microphone when their slider came under the pointer. On a touchpad, scrolling on a slider went much too far.
- Pressing a small button in the corner of a tile with the keyboard could lose the focus.
- Tiles for notifications and KDE Connect did nothing on a click when they were too small for their list.
- The audio settings opened nothing without PulseAudio Volume Control. They open Plasma's own page then.

## 0.8.6

### Fixed

- An island that lies over a panel dropped to the panel's edge for a moment, and showed up twice. This happened when it opened or closed with a bubble next to it, went from the control center to another view and back, was double-clicked, or closed because of a click beside it. Since Plasma 6.8, KWin pushes ordinary windows out from under a panel when they get or lose the keyboard. The island now uses the same kind of window as Plasma's panels, which stays exactly where it is.

### Changed

- With that, the island opens a little sooner after a click.
- In the edit mode, the place where a tile would go fades in.

## 0.8.5

No more jumps, skips and flashes. Every movement was recorded and checked frame by frame.

### Fixed

- The island seemed to skip about every half second while it moved. It now takes exactly one step for each frame that is drawn, instead of following a timer that is a little faster than the screen.
- Going back from a device with music or commands, its buttons jumped, and for a moment it said that the device isn't in reach.
- In the view of a device, parts vanished or were cut off when a player quit or the device came back. They fade now, and new ones wait until there is room.
- For one frame, the island could be missing or empty: when the bubble went back in, when music closed by itself next to a bubble, and when one window took over from another.
- The buttons of the music view turned grey while it was closing, and album art went dark for a moment with the next song.
- The dot for new notifications jumped when the pill got narrower.
- A transparent island got darker for a moment while it opened and closed.
- The heading and the buttons of the control center switched at once with the edit mode.

## 0.8.4

Smoother, everywhere.

### Changed

- The bubble takes its time: it only leaves once the island has almost arrived, swells out of it, and you can see the neck between them get thin and break.
- The island starts and stops more softly, and long ways take a little longer than short ones. It still follows the animation speed that is set in Plasma, but with a very quick setting it no longer rushes so much that it seems to jump.
- From the control center to a device, a notification or the timer, it moves at once instead of waiting for another window. Going back, the control center is exactly as you left it.
- What is in the island appears once there is room for it, instead of being cut off while it opens.
- Album art and its colour fade into the next one. The sound bars start and stop gently.

### Fixed

- A message that was swiped away came back for a moment before it was gone.
- When the pill changed what it shows, the old content jumped to the side.
- In the edit mode, a dropped tile and its preview came flying in from the corner.

## 0.8.3

### Fixed

- Tooltips could be far away from their button, or missing, after the island had gone from the control center to another view, such as a device, a notification or the timer, and back.

## 0.8.2

Drop it on the island, and your phone has it.

### New

- Hold files, a link or text over the island for a moment, and it opens with a field for each phone, tablet and computer that is paired through KDE Connect. Drop it on one of them to send it. The heading says who gets it before you let go.
- If you drop it beside the fields, or on the pill before it opens, nothing is sent yet: the island asks for the device, and you click it. With only one device there is no question.
- A phone that isn't there can be chosen as well. The files wait for it for up to ten minutes and are sent as soon as it appears. With an iPhone, that is when you open KDE Connect on it. Meanwhile, the pill or the bubble shows what is waiting, and a click lets you call it off.
- Folders and files on the network can't be sent this way. The island says so, and sends the rest.
- A setting turns all of this off.

## 0.8.1

What plays on your other devices stays with them.

### Changed

- Music and videos from devices that are connected through KDE Connect no longer show in the pill, in the bubble or in the media tile, and they no longer open the island. Before, a video on another computer could take over the island, and stay there while it was paused.
- They are in the KDE Connect tile instead: "Playing: …" under the device. Click the device for its picture, previous, pause and next. If several players are open there, a button switches between them.
- A browser that a device reports twice is shown once.

## 0.8.0

Your phone and your other computers at a glance.

### New

- The KDE Connect tile shows the battery of each device, and whether it is charging. While a device isn't there, it shows the last known state, such as "62% at 14:05". With an iPhone that is the normal case, because KDE Connect only runs there while its app is open.
- A click on a device opens it: send files, send the clipboard, ring it, open its files, ping it, or run a command that was set up on another computer. Only what the device supports is shown.
- The island says so when a file can't be sent because the device has gone away.

### Changed

- Devices come, go and change at once. Before, the island asked every 30 seconds while the control center was open.
- "Ping" has moved from the tile into the opened device. Sending files has taken its place.

## 0.7.2

More to show, and a crash fixed.

### Fixed

- Plasma could crash some time after a download or a copy had finished. This was in every version since 0.3.1, so please update.

### New

- A plain timer for tea or laundry, next to the focus timer. "Set a timer…" in the right-click menu, or its tile in the control center, asks how long: 5, 10, 15 or 30 minutes start it at once, any other time can be set with the buttons, the wheel or by typing it. Both timers can run together, and both go on after a restart.
- A sound when a timer is over, also during Do not disturb. A setting turns it off.
- All downloads and copies instead of only the newest one. The ring shows them together, and opening it lists each one with pause and cancel.
- A small sign in the pill while an application uses the camera, like the dot for the microphone. A setting turns it off.

### Changed

- The default control center has the new timer tile next to a smaller one for the focus timer. A layout you have changed stays as it is; the new tile is in the tray of the edit mode.

## 0.7.1

Two things at once.

### New

- When two things go on, the pill splits in two: a small bubble next to it shows the second one. With music and a focus timer, the song stays in the pill and the minutes that are left are in the bubble. The same goes for downloads, and for a critical notification.
- Click the bubble to open what is in it. What was open before moves into the bubble, so one click switches between the two. With the keyboard, that is Ctrl+Tab.
- Middle-click the bubble to pause the music, the timer or the download. Swipe it sideways to put it away until it has something new. "Swap pill and bubble" is in the right-click menu.
- The bubble is on the right of the pill, or on the left if there is no room or if you prefer that. Settings turn it off, or choose what it may show.

### Changed

- With music and a timer, or music and a download, the pill now shows the music and the bubble the other one. Before, the music was out of sight. With the bubble turned off, it is as it was.

## 0.7.0

Notifications you can rely on, also without Plasma's own notification widget.

### New

- If Plasma's notification widget is switched off, the island now does its work: it tells applications when their notification is over, plays the sounds they send along, mutes notification sounds during Do not disturb, and adds new applications to Plasma's notification settings. If the widget is there, it goes on doing that itself.
- The notifications in the control center are grouped by application, and new ones have a dot. A group opens with a click, and can be dismissed as a whole. A notification with buttons or a reply opens in full.
- A small dot in the pill while there are new notifications in the control center. A setting turns it off. A bell at the top of the control center leads to them.
- Finished and failed downloads and copies are shown, and stay in the list.
- After a full-screen window or Do not disturb, the island says once what came meanwhile.
- A click on a notification brings the window of its application to the front if there is nothing else to open.

### Changed

- A notification opens when it arrives, then leaves the pill and stays in the control center until you dismiss it. Only a critical one stays in the pill.
- Several at once take turns, a critical one first. More than three are summed up in one message.
- It stays open for as long as the application asks for, between 2 and 30 seconds, or else for as long as you have set.
- Nothing opens over a full-screen window, also if the island doesn't hide there.
- Plasma's settings for single applications count for the island, too: no pop-up, not in the history, or shown during Do not disturb. The same goes for its settings for low priority notifications.

### Fixed

- With several notifications at once only the last one was shown, even if there was a critical one among them.
- Only the newest eight were kept.
- A message that was interrupted by the volume or another short display didn't come back.

## 0.6.0

Do more without leaving the island.

### New

- Answer messages in the island, if the application offers it. While you type, nothing else takes its place, and what you haven't sent yet is still there when you come back.
- Music: jump in the song by dragging the bar, shuffle and repeat, switch between players, and click the cover to bring the player to the front. Only what the player supports is shown.
- Scrolling on the open music changes the volume, too.
- New tiles for the sound output, the volume of every app, the microphone, and Do not disturb: for an hour, until tomorrow morning, or until you switch it off.
- The Bluetooth tile lists your paired devices with their battery. A click connects or disconnects one.
- Mute the microphone from the right-click menu. The pill shows a crossed out microphone while an app is listening and it is muted.

### Changed

- The default control center has the new tiles in it. A layout you have changed stays as it is; the new tiles are in the tray of the edit mode.
- "+2 more" in a list is a button that shows the next ones.

### Fixed

- The colour of an album cover was missing when the same cover came back after a song without one.

## 0.5.3

Better with the keyboard and with a screen reader, tried out with Orca.

- The tiles can be moved, resized, hidden and brought back with the keyboard while they are edited. The README says how.
- The Tab key goes through the control center line by line, and the view scrolls along.
- Delete also dismisses a notification that is open.
- Screen readers get clearer names: "Bluetooth Discovery: Connected" instead of "Connected", which phone a button is for, the text of a notification, and names for all the fields in the settings.
- Alerts and the end of the focus timer are spoken, and so are notifications and the volume while the island replaces Plasma's pop-ups for them.

## 0.5.2

- The buttons of a notification stay, and work, for as long as the notification is in the island. They used to disappear once Plasma's own pop-up was gone. With Plasma 6.2 and 6.3 they still do, because Plasma ends the notification there.
- The folder button of a KDE Connect device now opens its files in the file manager. Before, it only mounted them without a word. It is only shown for devices that share their files, which iPhones and other computers don't.

## 0.5.1

- Fixed the island not appearing at all with Plasma 6.3 and older. It has now been tried out with Plasma 6.2, 6.3, 6.4 and 6.6 as well as 6.8. The README says what is missing with 6.0.
- Fixed only a corner of the control center being drawn when it was opened just as the pill changed its width, for example at the end of an alert.
- Fixed the setting that replaces Plasma's pop-ups for volume and brightness doing nothing with Plasma 6.2.

## 0.5.0

The first beta.

- Added Italian. The island follows Plasma's language. The README says how to add another one.
- Fixed KDE Connect devices that are connected being shown as unreachable, without their buttons, and with their address in the name. This happened with recent versions of KDE Connect, and when Plasma runs in another language than English.

## 0.4.5

- Scrolling with a touchpad changes the volume by how far the fingers move, one percent at a time. Before, every tiny movement counted as a whole step, so the volume jumped by large amounts. Mouse wheels work as before.

## 0.4.4

- Scrolling on the island always changes the system volume. While something was playing, it asked the player to change its own volume, which many players ignore.
- Scrolling sideways on a touchpad no longer changes the volume.
- Fixed the progress of a song being wrong after Plasma is restarted in the middle of it, with players that don't report where they are, such as Plexamp.
- Added screenshots to the README.

## 0.4.3

- Fixed notifications from scripts, such as `notify-send` with an icon, showing a bell instead of that icon in the pill, and in the control center's list.

## 0.4.2

- Fixed icons of a single colour, such as the bell of a notification without its own icon, being almost invisible on the island with a light colour scheme.

## 0.4.1

- Fixed the last song staying on the island after the player was closed, until Plasma was restarted. This happened while `playerctld` was running: Plasma lists it as a player of its own and does not notice when it has nothing left to repeat. The island now only follows the real players.

## 0.4.0

The island floats above your windows in its own window, and has a new look.

### Breaking

- The island no longer lives in a panel. Add the widget to the desktop once and drag the island where you want it, then remove the old Dynamic Island panel. If the widget is still in a panel, the island floats all the same, with your settings and tiles as they were.
- Removed the optional panel preset. Panel Colorizer is not needed any more. The README says how to remove an installed preset.

### New

- Press and hold the island to move it. It snaps to the horizontal centre and the top edge, and its position is saved per screen, relative to the screen size.
- The open island grows from wherever the pill is: down from the top half of the screen, up from the bottom half, and sideways only as far as needed to stay on screen.
- A right-click menu with the control center, the focus timer, Settings, Lock position and Reset position.
- The pill shows a slim bar when the volume, the microphone or a brightness changes, and short alerts for the charger, a low battery, a connected Bluetooth device and the power mode.
- Notifications have their buttons, for as long as Plasma lets the application answer. Swipe a notification sideways to dismiss it, in the pill or open.
- A focus timer with breaks and a ring that counts down in the pill. It is started from the right-click menu or its control center tile, and goes on after a restart.
- A small dot in the pill while the microphone is in use.
- Settings for the size, the text size and the transparency of the island, and for hiding it while nothing is going on. A shortcut from the widget's settings opens the control center.
- The island hides while a window is full screen on its monitor. This can be switched off.
- Optional, and off by default: switch Plasma's own pop-ups for notifications, or for volume and brightness, off while the island shows them. Everything is put back when this is switched off or the widget is removed.

### Changed

- New look in the colours of the project's logo, with its own symbols, so it is the same with every icon theme. The text in the pill is larger.
- The island is one shape that opens around its content, with a slight spring. The pill reacts to the first click at once; a second click still opens the control center.
- The pill is as wide as what it shows. When nothing is going on it shows the time, and the battery or the date.
- A ring around the picture in the pill shows how far a song or a download is. Music takes its colour from the album art.
- New control center: calmer tiles, lists for notifications and phones, and an edit mode that keeps the size of the tiles, with a tray for the hidden ones. Saved layouts keep working.
- Clearer settings page, with a way back to the default tiles.
- An island that opened by itself stays open while the pointer is on it, and one you opened yourself stays until you close it. New events no longer close an open control center.
- The island closes when the last thing it was showing is over, instead of switching to a placeholder.
- Plasma's "Do not disturb" keeps the island from opening by itself, except for critical notifications.
- Animations follow the animation speed set in Plasma, including switched off.
- The island also loads when a private Plasma module is missing, for example without the volume or network widget. Only what needs it is unavailable.

### Fixed

- The progress of a song stood still with players that only report it now and then, such as Plexamp. The island now counts by itself and follows the player when it says something new.
- With two downloads at once, the island kept showing the finished one while the other was still running.
- A notification that was updated with a new message did not open the island, and stayed behind newer ones.
- The play button did nothing for players that say they can't pause while they are paused.
- Films and other long tracks show hours.
- The first notification only showed up in the island once it had expired.
- Ordinary notifications were treated as critical: they were shown in red and took the place of downloads and keyboard layout changes.
- The brightness tile changed the second screen instead of the first when both can be adjusted.
- The volume tile showed at most 100% while the volume was higher.
- KDE Connect showed its "devices found" line as a device.
- The keyboard layout was sometimes announced when Plasma started, without a change.
- Clicking a button that is switched off closed the island.
- Pop-ups that open by themselves took the keyboard when the pointer passed over them, and Esc did not always close the island.
- `bluetoothctl` processes never ended on computers where the Bluetooth service is off. Bluetooth is now followed live, without `bluetoothctl`.

### For developers

- Split `main.qml` into one file per system integration, activity, tile and window. Colours, font sizes, corners, distances and durations are in one theme file.
- Added tests for the island's placement and motion, the control center's layout, command output, opening and closing, and the focus timer.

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
