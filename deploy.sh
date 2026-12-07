#!/usr/bin/env bash
set -euo pipefail

HOST="${RM2_HOST:-root@remarkable}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
QMD_FILE="$SCRIPT_DIR/backtopage-enhanced.qmd"
REMOTE_DIR="/home/root/xovi/exthome/qt-resource-rebuilder"
REMOTE_QMD="$REMOTE_DIR/backtopage-enhanced.qmd"

case "${1:-install}" in
    install|deploy)
        echo "Deploying $QMD_FILE -> $HOST:$REMOTE_QMD"
        ssh "$HOST" "mkdir -p '$REMOTE_DIR'"
        scp "$QMD_FILE" "$HOST:$REMOTE_QMD"
        echo "Restarting xochitl (with xovi)..."
        ssh "$HOST" "systemctl reset-failed xochitl.service 2>/dev/null || true; if [ -x /home/root/xovi/start ]; then /home/root/xovi/start; else systemctl restart xochitl; fi"
        echo "Done. Checking recent qmldiff logs..."
        sleep 4
        ssh "$HOST" "journalctl -u xochitl -n 40 --no-pager | grep -iE 'qmldiff|StatusIndicatorNotification|DocumentView' || true"
        ;;
    remove|uninstall)
        echo "Removing $HOST:$REMOTE_QMD"
        ssh "$HOST" "rm -f '$REMOTE_QMD' && systemctl restart xochitl"
        echo "Removed and restarted xochitl."
        ;;
    *)
        echo "Usage: $0 [install|remove]" >&2
        exit 1
        ;;
esac
