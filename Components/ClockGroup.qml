import QtQuick 2.15

Column {
    id: clock

    property date now: new Date()

    spacing: 4

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: clock.now = new Date()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.clock24h ? Qt.formatTime(clock.now, "HH:mm") : (clock.now.getHours() % 12 || 12) + Qt.formatTime(clock.now, ":mm")
        font.family: root.fontFamily
        font.pixelSize: 112 * root.fontScale
        font.weight: Font.Light
        color: root.fgColor
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(clock.now, config.DateFormat || "dddd, d MMMM")
        font.family: root.fontFamily
        font.pixelSize: 14 * root.fontScale
        font.letterSpacing: 0.8
        color: root.fgColor
    }

}
