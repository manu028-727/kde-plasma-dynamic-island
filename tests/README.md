Run the JavaScript tests with Node.js 18 or later. They cover the output parsers, notification text, what happens with a notification, what goes into the pill and what into the bubble, the progress of several downloads, what is remembered about devices and which symbol they get, what can be sent of a drop, which player is shown, whether every accent colour can be read, whether every setting has its place, reading saved presets, whether every translation and draft has all texts, the position of a song, island placement, the control center's layout, how its tiles make room for each other, where the pictures are while pill and bubble change places, and whether no two files need each other:

```bash
for test in tests/*.test.cjs; do node "$test"; done
```

Run the QML tests with Qt 6, Qt Quick Test and the Plasma QML modules installed. They cover opening and closing the island, with and without the bubble, the beat that it moves to, a window that somebody else closes, the focus timer, the network tile's sizing, live binding and mouse interaction, connecting to a Wi-Fi network and pairing a Bluetooth device with a pretend system, the media tile, the turns that notifications take, their list, setting a timer, the view of a device, and sending what is dropped on the island, the accent colour, the pill while nothing is going on, the height of the control center, its presets and its lists, the pages of the settings, the user, timer and slider tiles and the buttons in larger ones at every size, the ways to leave the session, commands and their answers, arranging the tiles on the real page with the mouse, a finger and the keyboard, and what a finger does differently from the mouse:

```bash
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qmltestrunner -input tests
```

Adjust the Qt tool path for your distribution. These tests use synthetic data. They do not change any settings and do not need a running Plasma session.

All of them run in `.github/workflows/ci.yml` on every push and pull request, the QML tests with the Plasma that Arch has at that time. They also run once a week without a change.
