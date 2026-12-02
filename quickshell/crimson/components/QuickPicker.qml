import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

FocusScope {
    id: picker
    property var entries: []
    property string placeholder: ""
    property string emptyText: "No results"
    property string previewImage: ""
    readonly property alias query: search.text
    readonly property var selected: entries[results.currentIndex] ?? null
    signal accepted(var entry)

    function focusSearch() { search.forceActiveFocus(); }
    function step(offset) {
        if (results.count)
            results.currentIndex = (results.currentIndex + offset + results.count) % results.count;
    }
    onEntriesChanged: results.currentIndex = Math.min(Math.max(0, results.currentIndex), entries.length - 1)

    ColumnLayout {
        anchors.fill: parent
        spacing: 9

        TextField {
            id: search
            Layout.fillWidth: true
            Layout.preferredHeight: 43
            leftPadding: 13
            color: Theme.ink
            selectionColor: Theme.crimson
            placeholderTextColor: Theme.muted
            placeholderText: picker.placeholder
            font.family: Theme.sans
            font.pixelSize: 15
            background: Rectangle {
                radius: 9
                color: Theme.background
                border.width: 1
                border.color: search.activeFocus ? Theme.crimson : Theme.line
            }
            Keys.onDownPressed: picker.step(1)
            Keys.onUpPressed: picker.step(-1)
            Keys.onReturnPressed: if (picker.selected) picker.accepted(picker.selected)
            Keys.onEnterPressed: if (picker.selected) picker.accepted(picker.selected)
            onTextChanged: results.currentIndex = 0
        }

        ListView {
            id: results
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: picker.entries
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool showGroup: index === 0
                    || picker.entries[index - 1]?.group !== modelData.group
                width: results.width - 8
                height: showGroup ? 77 : 49

                Caption {
                    visible: row.showGroup
                    width: parent.width
                    height: 28
                    verticalAlignment: Text.AlignVCenter
                    text: row.modelData.group
                    color: Theme.accent
                }

                AbstractButton {
                    id: button
                    y: row.showGroup ? 28 : 0
                    width: parent.width
                    height: 49
                    hoverEnabled: true
                    focusPolicy: Qt.NoFocus
                    Accessible.name: row.modelData.title
                    background: Rectangle {
                        radius: 8
                        color: row.index === results.currentIndex || button.hovered ? Theme.selected : Theme.background
                    }
                    contentItem: RowLayout {
                        spacing: 11
                        AppIcon {
                            iconName: row.modelData.icon || ""
                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 28
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Ink { Layout.fillWidth: true; text: row.modelData.title; elide: Text.ElideRight }
                            Ink {
                                Layout.fillWidth: true
                                text: row.modelData.detail || ""
                                visible: text !== ""
                                color: Theme.muted
                                elide: Text.ElideRight
                                font.pixelSize: 11
                            }
                        }
                    }
                    onClicked: picker.accepted(row.modelData)
                }
            }

            Ink { anchors.centerIn: parent; visible: !results.count; text: picker.emptyText; color: Theme.muted }
        }

        Image {
            Layout.fillWidth: true
            Layout.preferredHeight: visible ? 104 : 0
            visible: status === Image.Ready
            source: picker.previewImage
            asynchronous: true
            fillMode: Image.PreserveAspectFit
        }

        Caption { text: "↑ ↓  SELECT     ENTER  OPEN     ESC  CLOSE" }
    }
}
