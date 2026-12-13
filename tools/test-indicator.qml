import QtQuick 2.0
import Sailfish.Silica 1.0

// Pushes a second page and logs where the back indicator ends up compared with the page header.
ApplicationWindow {
    id: win
    initialPage: Component {
        Page {
            Timer {
                running: true
                interval: 1500
                onTriggered: pageStack.push(second)
            }
        }
    }
    Component {
        id: second
        Page {
            id: page
            PageHeader { id: header; title: "Zweite Seite" }
            Timer {
                running: true
                interval: 2500
                onTriggered: {
                    var ind = pageStack._pageStackIndicator._backPageIndicator()
                    console.log("NBTEST margin", page._notchBandMargin,
                                "indicatorCenterY", ind.mapToItem(null, 0, ind.height / 2).y,
                                "headerTop", header.mapToItem(null, 0, 0).y,
                                "headerHeight", header.height)
                    Qt.quit()
                }
            }
        }
    }
}
