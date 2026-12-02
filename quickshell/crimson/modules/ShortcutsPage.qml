import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../components"

FocusScope {
    id: page
    property var shortcuts: []
    property string errorText: ""
    readonly property var filtered: {
        const terms = search.text.toLowerCase().trim().split(/\s+/);
        return shortcuts.filter(shortcut => {
            const text = (shortcut.combo + " " + shortcut.description).toLowerCase();
            return terms.every(term => text.includes(term));
        });
    }

    function focusPage() {
        search.forceActiveFocus();
        if (!binds.running)
            binds.running = true;
    }

    function entry(bind) {
        const modifiers = [
            [64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"],
            [2, "Caps"], [16, "Mod2"], [32, "Mod3"], [128, "Mod5"]
        ];
        const aliases = {print: "PrtSc", space: "Space", escape: "Esc", return: "Enter",
                         mouse_down: "Scroll ↓", mouse_up: "Scroll ↑"};
        let key = bind.key || (bind.keycode ? "Code " + bind.keycode : "");
        key = aliases[key.toLowerCase()] || (key.length === 1 ? key.toUpperCase() : key);
        const combo = modifiers.filter(pair => bind.modmask & pair[0]).map(pair => pair[1]);
        combo.push(key || "Any key");
        const action = bind.arg ? [bind.dispatcher, bind.arg].filter(Boolean).join(" · ") : bind.dispatcher;
        const description = bind.description || action || "Lua action";
        const submap = bind.submap || "";
        return {combo: combo.join(" + "),
                description: submap && submap !== "default" && submap !== "reset"
                             ? description + "  [" + submap + "]" : description};
    }

    Process {
        id: binds
        command: ["hyprctl", "-j", "binds"]
        stdout: StdioCollector { id: result }
        onExited: (code, status) => {
            try {
                if (code !== 0 || status !== 0)
                    throw new Error();
                const active = JSON.parse(result.text);
                if (!Array.isArray(active))
                    throw new Error();
                page.shortcuts = active.map(bind => page.entry(bind));
                page.errorText = "";
            } catch (error) {
                page.shortcuts = [];
                page.errorText = "Could not read Hyprland shortcuts.";
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        TextField {
            id: search
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            leftPadding: 12
            placeholderText: "Search shortcuts"
            placeholderTextColor: Theme.muted
            color: Theme.ink
            selectionColor: Theme.crimson
            font.family: Theme.sans
            background: Rectangle {
                radius: 7
                color: Theme.background
                border.width: 1
                border.color: search.activeFocus ? Theme.crimson : Theme.line
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: rows
                anchors.fill: parent
                clip: true
                spacing: 4
                model: page.filtered
                ScrollBar.vertical: ScrollBar {}

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width - 12
                    height: 34
                    radius: 5
                    color: Theme.background

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 12
                        Ink {
                            Layout.preferredWidth: 196
                            text: modelData.combo
                            color: Theme.accent
                            font.family: Theme.mono
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Ink {
                            Layout.fillWidth: true
                            text: modelData.description
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                    HoverHandler { id: hover }
                    ToolTip.visible: hover.hovered
                    ToolTip.delay: 550
                    ToolTip.text: modelData.combo + "  •  " + modelData.description
                }
            }

            Ink {
                anchors.centerIn: parent
                visible: rows.count === 0
                color: Theme.muted
                text: binds.running ? "Reading shortcuts…" : page.errorText || "No matching shortcuts"
            }
        }
    }
}
