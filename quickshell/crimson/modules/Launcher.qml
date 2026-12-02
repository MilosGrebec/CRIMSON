import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import ".."
import "../components"

FocusScope {
    id: launcher
    required property var desktopState
    readonly property var apps: DesktopEntries.applications.values
    readonly property var filtered: {
        const query = search.text.toLocaleLowerCase().trim();
        const tokens = query.split(/\s+/).filter(Boolean);
        return apps.filter(entry => {
            const haystack = [entry.name, entry.genericName, entry.id, ...(entry.keywords ?? [])].join(" ").toLocaleLowerCase();
            return tokens.every(word => haystack.includes(word));
        }).sort((a, b) => {
            const aFirst = a.name.toLocaleLowerCase().startsWith(query);
            const bFirst = b.name.toLocaleLowerCase().startsWith(query);
            return aFirst === bFirst ? a.name.localeCompare(b.name) : aFirst ? -1 : 1;
        }).slice(0, 200);
    }
    function focusPage() { search.forceActiveFocus(); }
    function step(delta) {
        if (list.count)
            list.currentIndex = (list.currentIndex + delta + list.count) % list.count;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 13
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            Glyph { name: "apps"; ink: Theme.accent; Layout.preferredWidth: 19; Layout.preferredHeight: 19 }
            Ink {
                text: "Applications"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            Caption {
                visible: search.text.trim().length > 0
                text: list.count + (list.count === 1 ? " match" : " matches")
                font.letterSpacing: 0.5
            }
            TileButton {
                glyph: "close"
                glyphSize: 17
                implicitWidth: 35
                implicitHeight: 34
                hint: "Close · Esc"
                focusPolicy: Qt.NoFocus
                onClicked: launcher.desktopState.panel = ""
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 59
            radius: 8
            color: Theme.background
            border.color: search.activeFocus ? Theme.crimson : Theme.line
            border.width: 1

            Glyph { name: "search"; ink: Theme.accent; x: 16; width: 23; height: 23; anchors.verticalCenter: parent.verticalCenter }
            TextField {
                id: search
                anchors.fill: parent
                anchors.leftMargin: 51
                anchors.rightMargin: 16
                focus: true
                background: null
                padding: 0
                color: Theme.ink
                selectionColor: Theme.crimson
                placeholderText: "Search installed apps"
                placeholderTextColor: Theme.muted
                font.family: Theme.sans
                font.pixelSize: 18
                Keys.priority: Keys.BeforeItem
                Keys.onDownPressed: launcher.step(1)
                Keys.onUpPressed: launcher.step(-1)
                Keys.onReturnPressed: launcher.desktopState.launch(launcher.filtered[list.currentIndex])
                Keys.onEnterPressed: launcher.desktopState.launch(launcher.filtered[list.currentIndex])
                onTextChanged: list.currentIndex = 0
            }
        }
        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: launcher.filtered
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: AbstractButton {
                id: result
                required property var modelData
                required property int index
                width: ListView.view.width - 10
                height: 64
                hoverEnabled: true
                focusPolicy: Qt.NoFocus
                readonly property bool highlighted: result.index === list.currentIndex
                Accessible.name: modelData.name
                background: Rectangle {
                    radius: 8
                    color: result.highlighted ? Theme.selected : result.hovered ? Theme.raised : Theme.background
                    border.width: 1
                    border.color: result.highlighted ? Theme.crimson : Theme.line
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: 1
                        anchors.verticalCenter: parent.verticalCenter
                        width: 2
                        height: 28
                        radius: 1
                        color: Theme.accent
                        visible: result.highlighted
                    }
                }
                contentItem: RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 15
                    spacing: 12
                    Rectangle {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        radius: 8
                        color: result.highlighted ? Theme.raised : Theme.surface
                        AppIcon { anchors.centerIn: parent; iconName: result.modelData.icon; width: 32; height: 32 }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3
                        Ink {
                            Layout.fillWidth: true
                            text: result.modelData.name
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Ink {
                            Layout.fillWidth: true
                            text: result.modelData.genericName || result.modelData.comment || ""
                            visible: text.length > 0
                            elide: Text.ElideRight
                            color: Theme.muted
                            font.pixelSize: 11
                        }
                    }
                    Rectangle {
                        visible: result.highlighted
                        Layout.preferredWidth: 49
                        Layout.preferredHeight: 24
                        radius: 4
                        color: Theme.surface
                        border.color: Theme.crimson
                        Caption {
                            anchors.centerIn: parent
                            text: "Enter"
                            color: Theme.ink
                            font.letterSpacing: 0.4
                        }
                    }
                }
                onClicked: launcher.desktopState.launch(modelData)
            }
            Ink { anchors.centerIn: parent; visible: list.count === 0; text: "No apps found"; color: Theme.muted }
        }
        Caption { text: "↑ ↓  Navigate     Esc  Close"; font.letterSpacing: 0.5 }
    }
}
