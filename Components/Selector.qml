import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ComboBox {
    id: selector

    property bool accounts: false
    readonly property bool expanded: popup.visible
    readonly property bool interactive: count > 1

    textRole: "name"
    font.family: root.fontFamily
    font.pixelSize: (accounts ? 16 : 13) * root.fontScale
    font.weight: Font.Medium
    implicitHeight: Math.max(36, caption.implicitHeight + 12)
    implicitWidth: Math.min(288, caption.implicitWidth + 60)
    padding: 0
    leftPadding: 0
    rightPadding: 0
    topPadding: 0
    bottomPadding: 0
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    indicator: null
    popup.x: (width - popup.width) / 2
    popup.y: height + 8
    popup.width: 288
    popup.height: options.implicitHeight + popup.topPadding + popup.bottomPadding
    popup.margins: 12
    popup.focus: true
    popup.padding: 6

    background: Rectangle {
        radius: 12
        color: root.alpha(root.bgColor, selector.interactive && (selector.hovered || selector.expanded) ? 0.5 : 0)

        Behavior on color {
            ColorAnimation {
                duration: 150
            }

        }

    }

    contentItem: Item {
        Text {
            id: caption

            anchors.centerIn: parent
            width: Math.min(implicitWidth, Math.max(0, parent.width - 60))
            text: selector.currentText
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font: selector.font
            color: root.fgColor
        }

        SvgIcon {
            anchors.left: caption.right
            anchors.leftMargin: 6
            anchors.verticalCenter: caption.verticalCenter
            visible: selector.interactive
            icon: "chevron-down"
            iconSize: 14
            iconColor: selector.expanded ? root.accentColor : root.fgColor
            rotation: selector.expanded ? 180 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: 160
                }

            }

        }

        SvgIcon {
            anchors.right: caption.left
            anchors.rightMargin: 6
            anchors.verticalCenter: caption.verticalCenter
            visible: !selector.accounts
            icon: "monitor"
            iconSize: 14
            iconColor: root.accentColor
        }

    }

    popup.background: Rectangle {
        color: root.bgColor
        radius: 18
        border.color: root.borderColor
    }

    popup.contentItem: ListView {
        id: options

        implicitHeight: Math.min(240, contentHeight)
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        model: selector.popup.visible ? selector.delegateModel : null
        currentIndex: selector.highlightedIndex

        ScrollIndicator.vertical: ScrollIndicator {
            visible: options.interactive
        }

    }

    delegate: ItemDelegate {
        id: option

        readonly property bool selected: selector.currentIndex === index

        width: selector.popup.availableWidth
        padding: 10
        height: Math.max(44, contentItem.implicitHeight + 12)
        hoverEnabled: true
        highlighted: selector.highlightedIndex === index

        background: Rectangle {
            radius: 12
            color: option.selected ? root.alpha(root.accentColor, 0.16) : root.alpha(root.fgColor, option.highlighted || option.hovered ? 0.09 : 0)
        }

        contentItem: RowLayout {
            spacing: 12

            Loader {
                active: selector.accounts
                visible: active

                sourceComponent: Avatar {
                    width: 30
                    height: 30
                    username: model.name
                    accountIcon: model.icon || ""
                }

            }

            SvgIcon {
                visible: !selector.accounts
                icon: "monitor"
                iconColor: option.selected ? root.accentColor : root.fgColor
                iconSize: 16
            }

            Text {
                Layout.fillWidth: true
                verticalAlignment: Text.AlignVCenter
                text: model.name
                textFormat: Text.PlainText
                font.family: root.fontFamily
                font.pixelSize: 13 * root.fontScale
                font.weight: option.selected ? Font.DemiBold : Font.Normal
                color: root.fgColor
                elide: Text.ElideRight
            }

            SvgIcon {
                visible: option.selected
                icon: "check"
                iconSize: 16
                iconColor: root.accentColor
            }

        }

    }

}
