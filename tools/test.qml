import QtQuick 2.0
import Sailfish.Silica 1.0

ApplicationWindow {
    id: win
    initialPage: Component {
        Page {
            id: page
            SilicaFlickable {
                anchors.fill: parent
                contentHeight: col.height
                PullDownMenu { MenuItem { text: "Test" } }
                Column {
                    id: col
                    width: parent.width
                    PageHeader { id: header; title: "Notch-Test" }
                    Label { text: "Erste Zeile" }
                }
            }
            Timer {
                interval: 2500; running: true
                onTriggered: {
                    var p = page.mapToItem(null, 0, 0)
                    console.log("NBTEST enabled", win._notchBandEnabled, "margin", page._notchBandMargin,
                                "page y", p.y, "h", page.height, "screen", Screen.height,
                                "headerTopMargin", header._minimumTopMargin)
                    pageStack.push(dialogComp)
                }
            }
        }
    }
    Component {
        id: dialogComp
        Dialog {
            id: dlg
            DialogHeader { id: dh }
            Timer {
                interval: 1500; running: true
                onTriggered: console.log("NBTEST dialog margin", dlg._notchBandMargin, "y", dlg.mapToItem(null, 0, 0).y)
            }
        }
    }
}
