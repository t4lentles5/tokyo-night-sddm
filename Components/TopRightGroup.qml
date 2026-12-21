import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: controls

    readonly property bool choosing: power.visible
    readonly property var currentLayout: typeof keyboard !== "undefined" && keyboard.layouts ? keyboard.layouts[keyboard.currentLayout] : null
    readonly property bool showPower: String(config.ForceHideSystemButtons) !== "true" && (sddm.canSuspend || sddm.canReboot || sddm.canPowerOff)

    signal finished()

    visible: showPower || layoutLabel.visible
    width: status.implicitWidth + 8
    height: Math.max(40, status.implicitHeight + 8)
    radius: height / 2
    color: root.alpha(root.bgColor, 0.68)
    border.color: root.borderColor

    RowLayout {
        id: status

        anchors.centerIn: parent
        spacing: 8

        Text {
            id: layoutLabel

            Layout.leftMargin: 10
            Layout.rightMargin: controls.showPower ? 2 : 10
            visible: text.length > 0
            text: controls.currentLayout ? String(controls.currentLayout.shortName || "").toUpperCase() : ""
            font.family: root.fontFamily
            font.pixelSize: 12 * root.fontScale
            font.weight: Font.DemiBold
            color: root.fgColor
        }

        Rectangle {
            visible: layoutLabel.visible && controls.showPower
            implicitWidth: 1
            implicitHeight: 16
            color: root.alpha(root.fgColor, 0.2)
        }

        Rectangle {
            visible: controls.showPower
            implicitWidth: 32
            implicitHeight: 32
            radius: width / 2
            color: root.alpha(root.accentColor, toggle.containsMouse || power.visible ? 0.18 : 0)

            SvgIcon {
                anchors.centerIn: parent
                icon: "power"
                iconSize: 16
                iconColor: toggle.containsMouse || power.visible ? root.accentColor : root.fgColor
            }

            MouseArea {
                id: toggle

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.wake();
                    power.visible ? power.close() : power.open();
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }

            }

        }

    }

    Popup {
        id: power

        property int pending: -1

        x: parent.width - width
        y: parent.height + 8
        padding: 6
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        onClosed: {
            pending = -1;
            controls.finished();
        }

        Timer {
            id: reset

            interval: 4000
            onTriggered: power.pending = -1
        }

        background: Rectangle {
            color: root.bgColor
            border.color: root.borderColor
            radius: 16
        }

        contentItem: Column {
            Repeater {
                model: [qsTr("Suspend"), qsTr("Restart"), qsTr("Shut down")]

                ItemDelegate {
                    visible: [sddm.canSuspend, sddm.canReboot, sddm.canPowerOff][index]
                    width: 190 * root.fontScale
                    onClicked: {
                        if (power.pending !== index) {
                            power.pending = index;
                            reset.restart();
                            return ;
                        }
                        power.close();
                        if (index === 0)
                            sddm.suspend();
                        else if (index === 1)
                            sddm.reboot();
                        else
                            sddm.powerOff();
                    }

                    background: Rectangle {
                        radius: 10
                        color: root.alpha(root.fgColor, parent.hovered ? 0.12 : 0)
                    }

                    contentItem: RowLayout {
                        spacing: 10

                        SvgIcon {
                            icon: ["moon", "reload", "power"][index]
                            iconSize: 16
                            iconColor: power.pending === index ? root.accentColor : root.fgColor
                        }

                        Text {
                            Layout.fillWidth: true
                            text: power.pending === index ? qsTr("Confirm %1").arg(modelData) : modelData
                            color: power.pending === index ? root.accentColor : root.fgColor
                            font.family: root.fontFamily
                            font.pixelSize: 13 * root.fontScale
                        }

                    }

                }

            }

        }

    }

}
