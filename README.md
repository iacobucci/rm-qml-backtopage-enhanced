# qml-backtopage-enhanced

A lightweight `qmldiff` (`qt-resource-rebuilder`) mod for **xochitl** (tested on `3.28.0.172`) that keeps the **"Back to page N"** notification bar visible indefinitely after tapping an internal document link, and adds a close (`X`) button next to it so you can dismiss it whenever you want.

## How It Works

The mod patches two QML files at runtime via `xovi` + `qt-resource-rebuilder`:

1. **`/qt/qml/xofm/libs/system/qml/StatusIndicatorNotification.qml`**:
   - Inserts a `NotificationBar.Divider` and an icon-only `NotificationBar.Button` (`qrc:/ark/icons/x_medium`) after the primary action button.
   - The close button is only visible when `notification.onClose` is defined, so other notifications remain unchanged.
   - Clicking `X` invokes `notification.onClose()` and emits `dismissed()`.

2. **`/qml/device/view/documentview/DocumentView.qml`**:
   - Replaces `DeviceSceneView.onDisplayLinkNotification` to call `root.showNotification(..., 0, true)` (enabling `notificationBar.showWithoutTimeout = true`, removing the default 8-second timeout).
   - Updates `onClicked` (the **Back to page N** action) to also set `notificationBar.showWithoutTimeout = false` so the bar closes after navigating back.
   - Adds `onClose` to stop `messageTimer` and set `notificationBar.showWithoutTimeout = false` when the `X` button is tapped.

## Installation & Removal

Requires `xovi` and `qt-resource-rebuilder` installed on the reMarkable 2 (`root@remarkable` by default, override with `RM2_HOST`).

```bash
# Install and restart xochitl (with xovi)
./deploy.sh install

# Uninstall and restart xochitl
./deploy.sh remove
```
