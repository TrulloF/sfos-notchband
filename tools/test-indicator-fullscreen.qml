import QtQuick 2.0
import Sailfish.Silica 1.0

// Like test-indicator.qml, but the second page is a full-screen video-player-style page
// (CutoutMode.FullScreen): the back indicator must still move below the band in portrait.
ApplicationWindow {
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
            cutoutMode: CutoutMode.FullScreen
            Timer {
                running: true
                interval: 2500
                onTriggered: {
                    var ind = pageStack._pageStackIndicator._backPageIndicator()
                    console.log("NBTEST top", page._notchBandTop, "margin", page._notchBandMargin,
                                "indicatorTop", ind.mapToItem(null, 0, 0).y,
                                "indicatorCenterY", ind.mapToItem(null, 0, ind.height / 2).y)
                    Qt.quit()
                }
            }
        }
    }
}
