import QtQuick 2.0
import Sailfish.Silica 1.0

// A page that sets anchors.fill itself (like harbour-dwd) next to a normal page and one that keeps its fill:
// logs page position, header top margin, pull-down menu spacing and the back indicator.
ApplicationWindow {
    id: win
    initialPage: Component { TestPage { title: "normal" } }

    Component {
        id: fillPage
        TestPage { title: "fill"; anchors.fill: parent }
    }

    Component {
        id: keepPage
        TestPage { title: "keep"; anchors.fill: parent; property bool _notchBandKeepFill: true }
    }

    Timer {
        running: true
        interval: 5000
        onTriggered: pageStack.push(fillPage)
    }

    Timer {
        running: true
        interval: 9000
        onTriggered: pageStack.push(keepPage)
    }
}
