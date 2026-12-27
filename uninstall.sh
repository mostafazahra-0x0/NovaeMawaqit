#!/usr/bin/env bash
# Removes the Caelestia Mawaqit sidebar extension.
# Removes the seeded shell copy if the installer created it; otherwise
# restores the patched shell files from their .mawaqit-bak backups.
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_QS="$CONFIG_DIR/quickshell/caelestia"

if [[ ! -d "$USER_QS" ]]; then
    echo "Nothing to remove: $USER_QS does not exist"
    exit 0
fi

if [[ -f "$USER_QS/.mawaqit-copy" ]]; then
    rm -rf "$USER_QS"
    echo "Removed plugin and the shell copy seeded by the installer ($USER_QS)"
else
    restore_or_remove() {
        local f="$1"
        if [[ -f "$f.mawaqit-bak" ]]; then
            mv -f "$f.mawaqit-bak" "$f"
            echo "Restored $f"
        elif [[ -f "$f" ]]; then
            rm -f "$f"
            echo "Removed $f"
        fi
    }

    restore_or_remove "$USER_QS/modules/mawaqit/MawaqitCard.qml"
    restore_or_remove "$USER_QS/services/MawaqitService.qml"
    rmdir "$USER_QS/modules/mawaqit" 2>/dev/null || true
    rm -f "$USER_QS/.mawaqit-installed"

    for f in "$USER_QS/modules/ServiceLoader.qml" "$USER_QS/modules/sidebar/Content.qml"; do
        if [[ -f "$f.mawaqit-bak" ]]; then
            mv -f "$f.mawaqit-bak" "$f"
            echo "Restored $f"
        fi
    done
fi

echo
echo "Done. Config kept at $CONFIG_DIR/caelestia/mawaqit.json."
echo "Restart the shell to finish."
