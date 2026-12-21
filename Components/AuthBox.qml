import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Column {
    id: box

    readonly property int selectedSessionIndex: sessions.currentIndex
    property bool authenticating: false
    property bool failed: false
    readonly property bool choosing: users.expanded || sessions.expanded
    readonly property string username: users.currentText || userModel.lastUser || ""

    function forceFocus() {
        input.forceActiveFocus();
    }

    function clear() {
        input.clear();
        failed = false;
    }

    function submit() {
        if (!username || !input.length || authenticating || selectedSessionIndex < 0)
            return ;

        authenticating = true;
        failed = false;
        sddm.login(username, input.text, selectedSessionIndex);
    }

    width: 288
    spacing: 8

    Connections {
        function onLoginFailed() {
            box.authenticating = false;
            input.clear();
            box.failed = true;
            root.wake();
            box.forceFocus();
            shake.restart();
        }

        function onLoginSucceeded() {
            root.leaving = true;
            input.clear();
        }

        target: sddm
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 64
        height: width
        radius: width / 2

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            radius: width / 2
            color: root.bgColor
        }

        Avatar {
            anchors.fill: parent
            anchors.margins: 4
            username: box.username
            accountIcon: users.currentValue || ""
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.active && users.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: users.popup.open()
        }

        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.accentColor
            }

            GradientStop {
                position: 1
                color: root.errorColor
            }

        }

    }

    Selector {
        id: users

        accounts: true
        anchors.horizontalCenter: parent.horizontalCenter
        enabled: root.active && count > 1 && !box.authenticating
        model: userModel
        valueRole: "icon"
        currentIndex: Math.max(0, userModel.lastIndex)
        onActivated: {
            box.clear();
            box.forceFocus();
        }
        popup.onClosed: box.forceFocus()
    }

    Rectangle {
        width: parent.width
        height: Math.max(48, input.implicitHeight + 12)
        radius: height / 2
        color: root.alpha(root.bgColor, 0.68)
        border.color: box.failed ? root.errorColor : root.borderColor

        SequentialAnimation {
            id: shake

            NumberAnimation {
                target: shift
                property: "x"
                to: -8
                duration: 50
            }

            NumberAnimation {
                target: shift
                property: "x"
                to: 8
                duration: 50
            }

            NumberAnimation {
                target: shift
                property: "x"
                to: 0
                duration: 50
            }

        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 16
            spacing: 12

            TextField {
                id: input

                Layout.fillWidth: true
                Layout.fillHeight: true
                focus: true
                padding: 0
                background: null
                readOnly: box.authenticating
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: 14 * root.fontScale
                font.letterSpacing: length ? 4 * root.fontScale : 0
                placeholderText: box.authenticating ? qsTr("Verifying…") : qsTr("Password")
                placeholderTextColor: root.alpha(root.fgColor, 0.68)
                Keys.onPressed: {
                    root.wake();
                    event.accepted = false;
                }
                Keys.onEscapePressed: box.clear()
                onTextEdited: {
                    root.wake();
                    box.failed = false;
                }
                onAccepted: box.submit()
            }

            Item {
                implicitWidth: 32
                implicitHeight: 32

                SvgIcon {
                    anchors.centerIn: parent
                    icon: box.authenticating ? "reload" : "chevron-right"
                    iconSize: 16
                    iconColor: input.length ? root.fgColor : root.alpha(root.fgColor, 0.5)
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.active && input.length && !box.authenticating
                    cursorShape: Qt.PointingHandCursor
                    onClicked: box.submit()
                }

            }

        }

        transform: Translate {
            id: shift
        }

    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: box.failed
        text: qsTr("Login failed. Please try again.")
        font.family: root.fontFamily
        font.pixelSize: 12 * root.fontScale
        color: root.fgColor
    }

    Selector {
        id: sessions

        anchors.horizontalCenter: parent.horizontalCenter
        visible: count > 0
        enabled: root.active && interactive && !box.authenticating
        model: sessionModel
        currentIndex: Math.max(0, sessionModel.lastIndex)
        popup.onClosed: box.forceFocus()
    }

}
