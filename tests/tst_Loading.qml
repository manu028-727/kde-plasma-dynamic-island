import QtQuick
import QtTest

// Every file that can be used by itself has to load. In the widget one that doesn't takes the
// whole island with it.
TestCase {
    name: "Loading"

    function test_files_data() {
        return ["activities/DeviceExpanded", "activities/DevicePlayer", "activities/JobExpanded", "activities/JobRow", "activities/JobsExpanded", "activities/SendExpanded", "activities/SendTarget", "activities/WaitingExpanded", "DropCatcher", "SlideArea", "pill/TradingPictures", "island/TradeMotion", "controlcenter/RowSlider", "activities/SeekBar", "activities/TimerSetup", "activities/KeyboardLayoutExpanded", "activities/MusicExpanded", "activities/NotificationExpanded", "activities/TimerExpanded", "settings/ColorPicker", "theme/AccentChoice", "activities/GlanceActivity", "activities/IdleActivity", "activities/ListActivity", "activities/IdleThings", "settings/IdlePreview", "controlcenter/ControlLayout", "controlcenter/AppVolumesTile", "controlcenter/BluetoothTile", "controlcenter/ButtonTile", "controlcenter/ChoiceGrid", "controlcenter/ControlCenterPage", "controlcenter/SymbolButton", "controlcenter/PasswordRow", "controlcenter/RowMenu", "controlcenter/Shade", "system/WifiJoin", "system/BluetoothPairing", "controlcenter/BatteryTile", "system/Batteries", "controlcenter/MediaTile", "controlcenter/ModuleTile", "controlcenter/OutputsTile", "controlcenter/NetworkTile", "controlcenter/SliderTile", "controlcenter/RowMotion", "controlcenter/TileGallery", "controlcenter/EditBar", "controlcenter/SizeStrip", "controlcenter/TileHandles", "controlcenter/ModuleCard", "controlcenter/Glider", "controlcenter/MiniMap", "controlcenter/PresetCard", "controlcenter/PresetList", "controlcenter/RowSlide", "controlcenter/TileMenu", "controlcenter/UserPowerTile", "system/Clock", "system/DesktopAccent", "controlcenter/KdeConnectTile", "controlcenter/NotificationRow", "controlcenter/NotificationsTile", "controlcenter/TimerTile", "island/IslandSurface", "island/SplitShape", "pill/BubbleGestures", "pill/BubbleView", "island/IslandState", "island/Beat", "island/BubbleMotion", "pill/PillFace", "pill/PillGestures", "pill/PillMenu", "pill/PillView", "system/Alerts", "system/Audio", "system/Bluetooth", "system/Camera", "system/Brightness", "system/Commands", "system/FocusTimer", "system/Job", "system/Jobs", "system/backends/DeviceLink", "system/backends/Shell", "system/backends/KdeConnect", "system/CliDevice", "system/KdeConnect", "system/KeyboardLayouts", "system/Levels", "system/Media", "system/Microphone", "system/Network", "system/Outbox", "system/AppWindows", "system/NotificationCenter", "system/NotificationContent", "system/NotificationTurns", "system/PlasmaWidget", "system/PlasmaPopups", "system/Power", "system/Session", "windows/BubbleWindow", "windows/DragWindow", "windows/FloatingWindow", "windows/PillWindow", "windows/FullScreenWatch", "windows/LayerPlace", "windows/StageWindow"].map((file) => ({
                "tag": file
            }));
    }

    function test_files(data) {
        const component = Qt.createComponent("../contents/ui/" + data.tag + ".qml");
        compare(component.errorString(), "");
        compare(component.status, Component.Ready);
    }
}
