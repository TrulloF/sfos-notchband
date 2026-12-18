import QtQuick 2.0
import Sailfish.Silica 1.0

// Where the remorse bar sits on the screen: must be the same with the band on and off
ApplicationWindow {
    id: win
    allowedOrientations: Orientation.Portrait
    initialPage: Component {
        Page {
            id: page
            allowedOrientations: Orientation.Portrait
            property int run: 0
            RemorsePopup { id: bar }
            Timer {
                interval: 50; repeat: true; running: true
                property real last: -1
                onTriggered: {
                    if (run === 0) {
                        if (page.status !== PageStatus.Active) return
                        win._notchBandEnabled = true
                        run = 1
                        bar.execute("Test", function() {}, 60000)
                        return
                    }
                    var y = bar.mapToItem(null, 0, 0).y
                    if (y !== last || bar.y < 0) { last = y; return } // still moving
                    console.log("NBTEST band", win._notchBandEnabled, "page", page.mapToItem(null, 0, 0).y,
                                "bar", y, "expected", Screen.topCutout.height + Theme.paddingMedium)
                    if (run === 2) { bar.cancel(); Qt.quit(); return }
                    run = 2
                    win._notchBandEnabled = false
                    last = -1
                }
            }
        }
    }
}
