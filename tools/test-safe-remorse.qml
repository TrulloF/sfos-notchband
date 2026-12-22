// Safe remorse test: starts remorse countdowns and interrupts them; logs whether the action ran.
// Expected with the patch: every "ran" is false and "canceled" true, except the uninterrupted one.
import QtQuick 2.6
import Sailfish.Silica 1.0

ApplicationWindow {
    id: win
    property var log: ({})
    function note(k, v) { log[k] = v; console.log("SAFE", k, v) }

    initialPage: Component {
        Page {
            id: first
            SilicaListView {
                id: list
                anchors.fill: parent
                model: ListModel { id: m
                    ListElement { t: "a" }
                    ListElement { t: "b" }
                }
                delegate: ListItem { id: li; Label { text: t } }
            }
            Component { id: other; Page { } }
            Timer {
                id: steps
                property int n: 0
                interval: 900; repeat: true; running: true
                onTriggered: {
                    n++
                    if (n === 1) { // popup, then leave the page by pushing another
                        var p = Remorse.popupAction(first, "popup page change", function() { note("popup-page.ran", true) })
                        p.canceled.connect(function() { note("popup-page.canceled", true) })
                    } else if (n === 2) {
                        pageStack.push(other)
                    } else if (n === 3) {
                        pageStack.pop()
                    } else if (n === 5) { // item remorse, then destroy the list entry
                        var item = null, ch = list.contentItem.children
                        for (var i = 0; i < ch.length; i++) if (!item && ch[i].remorseDelete) item = ch[i]
                        var ri = item.remorseDelete(function() { note("item-destroy.ran", true) })
                        ri.canceled.connect(function() { note("item-destroy.canceled", true) })
                    } else if (n === 6) {
                        m.remove(0)
                    } else if (n === 8) { // uninterrupted popup must still run
                        Remorse.popupAction(first, "normal", function() { note("normal.ran", true) }, 1000)
                    } else if (n === 11) {
                        console.log("SAFE result", JSON.stringify(win.log))
                        Qt.quit()
                    }
                }
            }
        }
    }
}
