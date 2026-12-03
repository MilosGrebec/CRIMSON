import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#09090c"

    readonly property color ink: "#f4f0f2"
    readonly property color muted: "#bcb7c7"
    readonly property color accent: "#ef4444"
    property date now: new Date()
    property string message: ""
    property bool authenticating: false

    function signIn() {
        if (authenticating || !username.text.trim() || session.currentIndex < 0)
            return;
        authenticating = true;
        message = "";
        sddm.login(username.text.trim(), password.text, session.currentIndex);
        password.clear();
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.authenticating = false;
            root.message = "Sign-in failed. Try again.";
            password.forceActiveFocus();
        }
    }

    Image {
        anchors.fill: parent
        source: "crimson-lock-hud-wallpaper.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: "#b009090c" }

    component LoginField: TextField {
        id: field
        Layout.fillWidth: true
        Layout.preferredHeight: 45
        color: root.ink
        placeholderTextColor: root.muted
        selectionColor: "#b91c2c"
        leftPadding: 12
        rightPadding: 12
        font.family: "Inter"
        font.pixelSize: 15
        background: Rectangle {
            color: "#09090c"
            radius: 4
            border.width: 1
            border.color: field.activeFocus ? root.accent : "#46546c"
        }
    }

    component CrimsonButton: Button {
        id: button
        property bool primary: false
        hoverEnabled: true
        font.family: "Inter"
        font.pixelSize: 14
        implicitHeight: 38
        contentItem: Text {
            text: button.text
            font: button.font
            color: root.ink
            opacity: button.enabled ? 1 : 0.45
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 4
            color: button.primary ? (button.hovered ? "#c42133" : "#a81727")
                 : (button.hovered ? "#30232a" : "#e6141418")
            border.width: 1
            border.color: button.visualFocus ? root.accent : button.primary ? "#d13142" : "#46546c"
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    Rectangle {
        x: 34
        y: 32
        width: 26
        height: 2
        color: root.accent
    }
    Text {
        x: 72
        y: 23
        text: "SIGN IN"
        color: root.ink
        font.family: "DejaVu Sans Mono"
        font.pixelSize: 13
    }
    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 34
        anchors.bottomMargin: 28
        text: "Arch Linux"
        color: root.muted
        font.family: "DejaVu Sans Mono"
        font.pixelSize: 13
    }

    Column {
        id: hud
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.min(Math.round(root.height * 0.5) - 191,
                    Math.max(14, (root.height - height) / 2))
        width: Math.min(426, root.width - 40)
        spacing: 12

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: root.ink
            font.family: Qt.fontFamilies().includes("Orbitron") ? "Orbitron" : "JetBrains Mono"
            font.pixelSize: Math.min(118, Math.round(hud.width * 0.27), Math.round(root.height * 0.16))
            font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "ddd  /  dd MMMM yyyy")
            color: root.muted
            font.family: "DejaVu Sans Mono"
            font.pixelSize: 15
            bottomPadding: 7
        }

        Rectangle {
            width: parent.width
            height: form.implicitHeight + 38
            color: "#f20a101c"
            radius: 7
            border.width: 1
            border.color: "#46546c"

            Rectangle {
                x: 8
                width: 38
                height: 2
                color: root.accent
            }
            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: 8
                width: 24
                height: 2
                color: "#7ae2ef"
            }

            ColumnLayout {
                id: form
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 19
                spacing: 8

                Text {
                    text: "START SESSION"
                    color: root.accent
                    font.family: "DejaVu Sans Mono"
                    font.pixelSize: 12
                }

                LoginField {
                    id: username
                    text: userModel.lastUser || ""
                    placeholderText: "Username"
                    Accessible.name: "Username"
                    onAccepted: password.forceActiveFocus()
                }
                LoginField {
                    id: password
                    placeholderText: activeFocus ? "" : "Password"
                    Accessible.name: "Password"
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                    onAccepted: root.signIn()
                }
                CrimsonButton {
                    Layout.fillWidth: true
                    primary: true
                    text: root.authenticating ? "Signing in…" : "Sign in"
                    enabled: !root.authenticating && username.text.trim().length > 0 && session.currentIndex >= 0
                    onClicked: root.signIn()
                }
                Text {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.message || (keyboard.capsLock ? "Caps Lock is on" : "")
                    textFormat: Text.PlainText
                    color: "#ff969e"
                    font.pixelSize: 12
                }

                ComboBox {
                    id: session
                    Layout.fillWidth: true
                    Layout.topMargin: 7
                    model: sessionModel
                    textRole: "name"
                    currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : (count > 0 ? 0 : -1)
                    font.family: "Inter"
                    Accessible.name: "Desktop session"
                    palette.base: "#141418"
                    palette.window: "#141418"
                    palette.button: "#141418"
                    palette.buttonText: root.ink
                    palette.text: root.ink
                    palette.highlight: "#9a1a28"
                }
                ComboBox {
                    Layout.fillWidth: true
                    visible: keyboard.enabled && keyboard.layouts.length > 1
                    model: keyboard.layouts
                    textRole: "longName"
                    currentIndex: keyboard.currentLayout
                    onActivated: function(index) { keyboard.currentLayout = index; }
                    Accessible.name: "Keyboard layout"
                    palette.base: "#141418"
                    palette.window: "#141418"
                    palette.button: "#141418"
                    palette.buttonText: root.ink
                    palette.text: root.ink
                    palette.highlight: "#9a1a28"
                }
            }
        }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 8

        CrimsonButton { text: "Restart"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        CrimsonButton { text: "Power off"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Component.onCompleted: {
        if (username.text.trim())
            password.forceActiveFocus();
        else
            username.forceActiveFocus();
    }
}
