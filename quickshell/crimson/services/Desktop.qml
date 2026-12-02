import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Scope {
    id: desktop
    readonly property bool preview: String(Quickshell.env("CRIMSON_PREVIEW")) === "1"
    readonly property string primary: Quickshell.screens.find(screen => screen.name === Settings.primaryOutput)?.name
                                      ?? Quickshell.screens.find(screen => !Settings.compactOutputs.includes(screen.name))?.name
                                      ?? Quickshell.screens[0]?.name ?? ""
    property string panel: ""
    property string panelScreen: ""
    property bool gaming: false
    property bool dnd: false
    readonly property alias stats: statsService
    readonly property alias clipboardHistory: clipboardService
    ClipboardHistory { id: clipboardService; enabled: !desktop.preview }
    readonly property alias media: mediaService
    readonly property alias inbox: inboxService
    readonly property alias clock: clockService

    function toggle(name, output) {
        const screenName = output || Hyprland.focusedMonitor?.name || primary;
        if (panel === name && panelScreen === screenName) {
            panel = "";
        } else {
            panelScreen = screenName;
            panel = name;
        }
    }

    function toggleGaming() {
        gaming = !gaming;
        panel = "";
    }

    function activateWorkspace(id, output, workspace) {
        if (workspace) {
            workspace.activate();
            return;
        }
        if (!Number.isInteger(id) || id < 1 || id > 10000)
            return;
        if (output && Hyprland.focusedMonitor?.name !== output && /^[A-Za-z0-9_.-]+$/.test(output))
            Hyprland.dispatch('hl.dsp.focus({ monitor = "' + output + '" })');
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })");
    }

    function launch(entry) {
        if (!entry)
            return;
        if (entry.runInTerminal) {
            Quickshell.execDetached({
                command: ["kitty", "--"].concat(Array.from(entry.command)),
                workingDirectory: entry.workingDirectory || ""
            });
        } else {
            entry.execute();
        }
        panel = "";
    }

    function windowApp(window) {
        const data = window.lastIpcObject ?? {};
        const appId = window.wayland?.appId || data.initialClass || data.class || "";
        const app = appId ? DesktopEntries.heuristicLookup(appId) : null;
        return { appId: appId, name: app?.name || appId || "Window", icon: app?.icon || appId };
    }

    function workspaceApps(workspace) {
        if (!workspace)
            return [];
        const apps = [];
        const seen = new Set();
        for (const window of Hyprland.toplevels.values) {
            if (window.workspace?.id !== workspace.id)
                continue;
            const app = windowApp(window);
            const key = app.appId.toLowerCase();
            if (!seen.has(key)) {
                seen.add(key);
                apps.push(app);
            }
            if (apps.length === 3)
                break;
        }
        return apps;
    }

    Timer {
        id: sidebarClientRefresh
        interval: 80
        onTriggered: Hyprland.refreshToplevels()
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindowv2", "moveworkspacev2",
                 "monitoraddedv2", "monitorremoved"].includes(event.name))
                sidebarClientRefresh.restart();
        }
    }

    function windowFor(appId) {
        const target = appId.toLowerCase().replace(/\.desktop$/, "");
        const windows = Hyprland.toplevels.values.filter(window => {
            const data = window.lastIpcObject ?? {};
            return [data.class, data.initialClass, window.wayland?.appId].some(name =>
                name && name.toLowerCase().replace(/\.desktop$/, "") === target);
        });
        return windows.find(window => window.activated) ?? windows[0] ?? null;
    }

    function focusWindow(window) {
        const hex = (window.lastIpcObject?.address || window.address || "").replace(/^0x/, "");
        // CRIMSON minimize
        if (window.workspace?.name?.startsWith("special:crimson-minimized-")
                && /^[0-9a-f]+$/i.test(hex)) {
            Quickshell.execDetached(["hyprctl", "eval", 'crimson_minimize.restore("0x' + hex + '")']);
            return;
        }
        if (/^[0-9a-f]+$/i.test(hex))
            Hyprland.dispatch('hl.dsp.focus({ window = "address:0x' + hex + '" })');
    }

    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (desktop.panel && !Quickshell.screens.some(screen => screen.name === desktop.panelScreen))
                desktop.panel = "";
        }
    }
    readonly property alias fullscreenState: fullscreenStateService
    FullscreenState { id: fullscreenStateService }
    SystemClock { id: clockService; precision: SystemClock.Minutes }
    SystemStats { id: statsService; paused: desktop.gaming && desktop.panel !== "controls" }
    MediaAudio { id: mediaService }
    readonly property alias audioRouting: audioService
    AudioRouting { id: audioService }
    Inbox {
        id: inboxService
        enabled: !desktop.preview
        quiet: desktop.gaming || desktop.dnd
        reading: desktop.panel === "notifications"
    }
}
