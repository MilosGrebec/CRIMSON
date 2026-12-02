import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Scope {
    id: inbox
    required property bool enabled
    property bool quiet: false
    property bool reading: false
    property int unread: 0
    property var toast: null
    readonly property var entries: server.item ? server.item.trackedNotifications.values.slice().reverse() : []

    onReadingChanged: if (reading) { unread = 0; hideToast(); }
    onQuietChanged: if (quiet) hideToast()
    onEntriesChanged: {
        if (toast && !entries.includes(toast))
            hideToast();
        if (!entries.length)
            unread = 0;
    }

    function hideToast() {
        toast = null;
        toastTimer.stop();
    }
    function clear() {
        const pending = entries.slice();
        hideToast();
        unread = 0;
        for (const entry of pending) {
            if (entry)
                entry.dismiss();
        }
    }

    Timer { id: toastTimer; onTriggered: inbox.hideToast() }
    LazyLoader {
        id: server
        active: inbox.enabled
        NotificationServer {
            bodySupported: true
            bodyMarkupSupported: false
            imageSupported: true
            actionsSupported: true
            persistenceSupported: true
            keepOnReload: true
            onNotification: notification => {
                notification.tracked = true;
                if (inbox.entries.length > 50)
                    inbox.entries[inbox.entries.length - 1]?.dismiss();
                if (!inbox.reading && !notification.lastGeneration) {
                    inbox.unread = Math.min(99, inbox.unread + 1);
                    if (!inbox.quiet) {
                        inbox.toast = notification;
                        toastTimer.interval = notification.expireTimeout > 0
                            ? Math.max(1800, Math.min(12000, notification.expireTimeout)) : 5500;
                        toastTimer.restart();
                    }
                }
            }
        }
    }
}
