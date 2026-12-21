import QtGraphicalEffects 1.0
import QtQuick 2.15

Rectangle {
    id: avatar

    property string username
    property string accountIcon
    readonly property bool custom: thumbnail.status === Image.Ready

    radius: width / 2
    color: root.bgColor

    Text {
        anchors.centerIn: parent
        visible: !avatar.custom && (root.software || fallback.status !== Image.Ready)
        text: avatar.username.charAt(0).toUpperCase()
        font.family: root.fontFamily
        font.pixelSize: parent.width * 0.42
        color: root.fgColor
    }

    Image {
        id: thumbnail

        anchors.fill: parent
        source: avatar.username ? "file:///var/tmp/minflair-avatar-" + encodeURIComponent(avatar.username) + ".png" : ""
        asynchronous: true
        smooth: true
        mipmap: true
    }

    Image {
        id: fallback

        anchors.fill: parent
        source: !avatar.custom && avatar.accountIcon ? avatar.accountIcon : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    Rectangle {
        id: mask

        anchors.fill: parent
        radius: width / 2
        visible: false
    }

    OpacityMask {
        anchors.fill: parent
        source: fallback
        maskSource: mask
        visible: !avatar.custom && !root.software && fallback.status === Image.Ready
    }

}
