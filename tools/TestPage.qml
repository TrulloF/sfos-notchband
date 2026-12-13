import QtQuick 2.0
import Sailfish.Silica 1.0

// Used by test-fill.qml
Page {
    id: page
    property string title

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: header.height
        PullDownMenu { id: menu; MenuItem { text: "Test" } }
        PageHeader { id: header; title: page.title }
    }

    Timer {
        running: page.status === PageStatus.Active
        interval: 1000
        onTriggered: {
            var ind = pageStack._pageStackIndicator ? pageStack._pageStackIndicator._backPageIndicator() : null
            console.log("NBTEST", page.title, "height", page._notchBandHeight, "margin", page._notchBandMargin,
                        "pageY", page.y, "pageH", page.height, "parentH", page.parent ? page.parent.height : -1, "headerTopMargin", header.topMargin,
                        "menuMarkerInPage", menu.mapToItem(page, 0, menu._menuIndicatorPosition).y, "fill", page.anchors.fill !== null,
                        "indicatorCenterY", ind ? ind.mapToItem(null, 0, ind.height / 2).y : "-")
            var prev = pageStack.previousPage(page)
            if (prev)
                console.log("NBTEST previous", prev.title, "margin", prev._notchBandMargin, "pageY", prev.y,
                            "pageH", prev.height, "state", prev.orientation)
            if (page.title === "keep")
                Qt.quit()
        }
    }
}
