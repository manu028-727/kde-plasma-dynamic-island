# Release Checklist

Use this before publishing a new GitHub release or KDE Store update.

1. Bump `KPlugin.Version` in `metadata.json`.
2. Add the matching section to `CHANGELOG.md`.
   If a text has changed, also run `scripts/translations.sh` and translate what is new in `po/`.
3. Run the automated checks:

   ```bash
   for test in tests/*.test.cjs; do
     node "$test"
   done
   for file in $(find contents -name '*.qml'); do
     qmlformat "$file" > /dev/null
   done
   for file in $(find contents -name '*.js'); do
     qmllint "$file"
   done
   scripts/package.sh
   unzip -t dynamic-island-*.plasmoid
   ```

   On a Plasma 6 system, also run the QML tests:

   ```bash
   qmltestrunner -input tests
   ```

4. Validate appstream metadata:

   ```bash
   kpackagetool6 --type Plasma/Applet --appstream-metainfo .
   ```

5. Reinstall locally:

   ```bash
   kpackagetool6 --type Plasma/Applet --upgrade .
   ```

6. Clear the QML cache and restart Plasma:

   ```bash
   rm -rf ~/.cache/plasmashell/qmlcache
   systemctl --user restart plasma-plasmashell.service
   ```

7. Test the island:

   - adding the widget to an empty desktop: the island appears where it was dropped
   - moving it, locking it, resetting its position, and its position after a restart
   - opening it near each corner, and clicking beside it: the window below gets the click
   - a widget that is still in a panel, and an upgrade from the last release with a saved layout
   - hiding behind a full-screen window, and hiding while idle
   - a second monitor with another scale: dragging the island there, and plugging it in and out
   - animations switched off in Plasma, at twice the speed, and at half of it
   - every movement, recorded frame by frame: no step much larger than the one before, no frame without the island, nothing that appears or vanishes at once
   - the same once more with the island over a panel, with a bubble, a double click and a click beside it: its upper edge never moves
   - without `org.kde.layershell`, without `org.kde.plasma.plasma5support`, and on a Plasma before 6.6: it still opens, moves and closes
   - with a finger (KWin's fake input can send one): opening, closing, moving, the menu, swiping, scrolling with the finger on a wide slider, and arranging tiles
   - the accent colours: its own, the desktop's (also when only the accent changes there, and with a Plasma theme that has colours of its own), a very dark one, a yellow and a red one, and the one of the music over several songs
   - what the pill does while nothing is going on: all four ways, the pointer passing over it and resting on it, a click on it, and things that aren't there
   - every page of the settings: change something on each, apply it, and look at it again
   - an upgrade with settings of the last release: all of them are kept, and so are the position and the tiles

8. Test what it shows:

   - media playback start, pause, previous, next, and the progress bar when the next song starts by itself, with more than one player, and closing the player, also while `playerctld` runs
   - a notification with a picture, one with buttons, and swiping one away
   - ten notifications at once with a critical one among them, with Plasma's notification widget and without it, and the newest on top in the list, also with Plasma 6.3
   - notifications during a full-screen window and during Do not disturb: nothing opens until it is over
   - answering a message in the island, while another one arrives, and with Esc
   - jumping in a song, shuffle and repeat, two players, and a player that ignores a jump
   - a download or a large file copy, and two at once
   - dropping files, a link and text: on a device, beside them, on the pill before it opens, on a phone that isn't there, and passing over the island without dropping
   - a player on another device of KDE Connect, with and without music here: it is only in the KDE Connect tile and in the view of its device
   - scrolling on the island with a wheel and with a touchpad, volume keys, brightness keys, charger, Bluetooth device, and the microphone dot
   - focus timer: start, pause, end, break
   - plain timer: set with a click, by typing and from its tile, both timers at once, and both ending in the same minute
   - several downloads at once, one paused and one cancelled, and what is left after they have finished
   - the camera sign, together with the dot for the microphone
   - music with a timer, music with a download, and all three: the bubble comes out and goes back in, opens, switches, moves along when the island is dragged, and changes sides at the edge of the screen
   - a click in the gap between the pill and the bubble reaches the window below
   - the pointer resting on the bubble until the time of what is open is over, and then leaving: it closes
   - a swipe while its message goes away by itself: the next one is in its place
   - a swipe while another message waits: that one comes, with its text
   - a title, an application and a song that are called `<img src="http://…">`: nothing is loaded, and they are shown as they are
   - the sound server, Bluetooth and KDE Connect's service stopping and starting again
   - both "Instead of Plasma's own pop-ups" settings: on, off, and removing the widget while they are on, by hand, by a script and by uninstalling it

9. Test the control center:

   - open and close, click-to-focus, and outside-click dismissal
   - power menu opens without closing the control center, and lists only what the computer can do
   - log out, restart and shut down bring up Plasma's own question (try it with pretend receivers, see `system/Session.qml`)
   - with and without the title: editing from the button at the end, the right-click menu and the menu key, and the button for new notifications
   - every tile at every size, with a long name, small and large text, and in every language, drafts as well (`scripts/translations.sh --try de`): nothing of our own texts is cut off
   - scrolling through the page with the pointer over the sliders: nothing changes but the page
   - its height: many tiles, two tiles, the limit at 40 and 100 %, an island at the bottom of the screen, and saving a layout that is higher or lower
   - presets: choosing each, saving one, typing its name, renaming, replacing and removing it, undoing, and nothing in the list that nobody has saved
   - a small tile for each list: opening it, going on to a device or a message, and back step by step
   - dismissing one message, all of them, and one right before the control center is closed
   - edit mode: beginning and ending it, with and without the heading, also with Esc and with a click beside the island: every change is still there
   - dragging a tile onto another one, between two rows, and to the end of a page that scrolls; resizing it at each edge, and with the ready-made sizes
   - hiding one, adding one with a click and by dragging it out, and undoing all of that
   - the same with the keyboard and with a finger
   - tooltips next to their buttons, also after opening a device or the timer from its tile and going back
   - brightness and volume sliders, including a missing audio sink/backlight
   - network tile: connected/disconnected Ethernet and Wi-Fi, networking disabled, multiple adapters, IPv6, VPNs, the Wi-Fi switch, and compact sizes
   - Wi-Fi nearby: a known network, an open one, a new one with a wrong and with the right password, one that wants a user name, disconnecting and forgetting, and that the search ends with the list
   - Bluetooth and KDE Connect lists with more than three devices
   - KDE Connect with a phone, an iPhone and another computer: battery, going away and coming back, sending a file with progress, the clipboard, ringing, and a file for a device that has just gone away
   - connecting and disconnecting a Bluetooth device, and one that is out of reach
   - pairing: headphones, a phone with a code, a keyboard, cancelling, forgetting, and that the search ends with the list
   - the battery tile with and without a battery in the computer, with a mouse, headphones and a phone
   - sound output, app volumes, microphone, and the three ways to be left alone

10. Create a tag matching the metadata version, optionally with a prerelease suffix:

    ```bash
    git tag v0.9.7-beta
    git push origin v0.9.7-beta
    ```

    CI builds the `.plasmoid`, validates the version, and publishes the GitHub release. Tags with a suffix are marked as prereleases.

11. Copy the GitHub release notes/changelog into KDE Store. Replace its screenshots when the look has changed; it takes five at most.
