import "Components"
import QtQuick 2.15
import QtQuick.Window 2.15

Rectangle {
    id: root

    property var paletteData: ({
    })
    property var preferences: ({
    })
    readonly property color bgColor: paletteData.opaqueBg || paletteData.bg || config.BackgroundColor || "#16161e"
    readonly property color fgColor: paletteData.fg || "#f1f0f4"
    readonly property color accentColor: paletteData.accent || config.AccentColor || config.MainColor || "#7aa2f7"
    readonly property color errorColor: paletteData.accentComplementary || accentColor
    readonly property color borderColor: paletteData.border || alpha(fgColor, 0.14)
    readonly property string fontFamily: preferences.fontFamily || paletteData.fontFamily || paletteData.font || config.Font || "Geist"
    readonly property real fontScale: Math.max(0.75, Math.min(2, Number(preferences.fontScale) || 1))
    readonly property bool clock24h: typeof preferences.clock24h === "boolean" ? preferences.clock24h : !/ap/i.test(config.HourFormat || "")
    readonly property url fallbackImage: Qt.resolvedUrl(config.Background || "Backgrounds/win11.png")
    readonly property bool software: GraphicsInfo.api === GraphicsInfo.Software
    property bool active: false
    property bool leaving: false
    property real intro: 0
    property real outro: 0

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function readSettings(name, apply) {
        var request = new XMLHttpRequest();
        request.open("GET", "file:///var/tmp/sddm-theme/" + name);
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE || !request.responseText)
                return ;

            try {
                var data = JSON.parse(request.responseText);
                if (data && typeof data === "object")
                    apply(data);

            } catch (error) {
                console.warn("Invalid SDDM settings", name);
            }
        };
        request.send();
    }

    function wake() {
        if (leaving)
            return ;

        active = true;
        idle.restart();
    }

    width: Number(config.ScreenWidth) || Screen.width
    height: Number(config.ScreenHeight) || Screen.height
    color: bgColor
    Component.onCompleted: {
        readSettings("colorscheme.json", function(data) {
            root.paletteData = data;
        });
        readSettings("settings_prefs.json", function(data) {
            root.preferences = data;
        });
        auth.forceFocus();
    }

    Timer {
        id: idle

        interval: 12000
        onTriggered: {
            if (auth.authenticating || auth.choosing || controls.choosing) {
                restart();
                return ;
            }
            root.active = false;
            auth.clear();
            auth.forceFocus();
        }
    }

    Background {
        anchors.fill: parent
        opacity: root.intro
    }

    HoverHandler {
        property point lastPosition
        property bool initialized: false

        onPointChanged: {
            if (point.position.x === lastPosition.x && point.position.y === lastPosition.y)
                return ;

            lastPosition = point.position;
            if (initialized)
                root.wake();

            initialized = true;
        }
    }

    MouseArea {
        anchors.fill: parent
        onPressed: {
            root.wake();
            auth.forceFocus();
        }
    }

    Item {
        anchors.fill: parent
        enabled: !root.leaving
        opacity: root.intro * (1 - root.outro)

        Column {
            anchors.centerIn: parent
            spacing: 24
            anchors.verticalCenterOffset: root.active ? 0 : (auth.height + spacing) * scale / 2
            scale: Math.min(1, (parent.width - 48) / width, (parent.height - 120) / height)

            ClockGroup {
                anchors.horizontalCenter: parent.horizontalCenter
            }

            AuthBox {
                id: auth

                anchors.horizontalCenter: parent.horizontalCenter
                opacity: root.active ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 250
                    }

                }

            }

            Behavior on anchors.verticalCenterOffset {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }

            }

        }

        TopRightGroup {
            id: controls

            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 24
            enabled: !auth.authenticating
            opacity: root.active ? 1 : 0.85
            onFinished: auth.forceFocus()

            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }

            }

        }

        transform: Translate {
            y: 20 * (1 - root.intro - root.outro)
        }

    }

    NumberAnimation on intro {
        to: 1
        duration: 700
        easing.type: Easing.InOutSine
    }

    NumberAnimation on outro {
        running: root.leaving
        to: 1
        duration: 350
        easing.type: Easing.InOutCubic
    }

}
