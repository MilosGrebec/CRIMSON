import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../components"

QuickPicker {
    id: overview
    required property var desktopState

    function focusPage() { focusSearch(); }

    placeholder: "Search windows, apps or workspaces"
    emptyText: "No matching windows"
    entries: {
        const terms = query.trim().toLowerCase().split(/\s+/).filter(Boolean);
        const windows = Hyprland.toplevels.values.map(window => {
            const workspace = window.workspace;
            const monitor = workspace?.monitor || window.monitor;
            const output = monitor?.name || "Unknown output";
            const app = desktopState.windowApp(window);
            const title = window.title || app.name;
            const name = workspace?.name || "—";
            return {
                title: title,
                detail: app.name,
                icon: app.icon,
                group: output + "  ·  Workspace " + name,
                rank: workspace?.id ?? 0,
                window: window,
                search: (title + " " + app.name + " " + app.appId + " " + output + " " + name).toLowerCase()
            };
        });
        return windows.filter(item => terms.every(term => item.search.includes(term)))
            .sort((a, b) => a.group.split("  ·  ")[0].localeCompare(b.group.split("  ·  ")[0])
                || a.rank - b.rank || a.group.localeCompare(b.group) || Number(b.window.activated) - Number(a.window.activated)
                || a.title.localeCompare(b.title));
    }

    onAccepted: item => {
        const window = item.window;
        desktopState.panel = "";
        if (window)
            desktopState.focusWindow(window);
    }
}
