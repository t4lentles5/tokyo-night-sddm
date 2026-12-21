import QtGraphicalEffects 1.0
import QtQuick 2.15

Rectangle {
    property real focusAmount: root.active ? 1 : 0
    readonly property real depth: (1 - root.intro * (1 - focusAmount)) * (1 - root.outro)

    color: root.bgColor
    clip: true

    Image {
        id: wallpaper

        anchors.fill: parent
        source: "file:///var/tmp/sddm-theme/wallpaper.png"
        onStatusChanged: {
            if (status === Image.Error && source !== root.fallbackImage) {
                source = root.fallbackImage;
            }
        }
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        scale: 1 + parent.depth * 0.03
    }

    FastBlur {
        anchors.fill: parent
        source: wallpaper
        scale: wallpaper.scale
        radius: 24
        cached: true
        opacity: parent.depth
        visible: !root.software && opacity > 0
    }

    Rectangle {
        anchors.fill: parent
        opacity: 1 - root.outro

        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.alpha(root.bgColor, 0.48)
            }

            GradientStop {
                position: 0.5
                color: root.alpha(root.bgColor, 0.66)
            }

            GradientStop {
                position: 1
                color: root.alpha(root.bgColor, 0.48)
            }

        }

    }

    Behavior on focusAmount {
        NumberAnimation {
            duration: 350
            easing.type: Easing.OutCubic
        }

    }

}
