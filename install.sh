#!/usr/bin/env bash
# Installer for the Caelestia Mawaqit sidebar extension.
# - Copies the QML module and service into the user shell config
# - Creates ~/.config/caelestia/mawaqit.json from the example (keeps yours)
# - Patches modules/ServiceLoader.qml to start MawaqitService
# - Patches modules/sidebar/Content.qml to show MawaqitCard
# Idempotent: safe to re-run after shell updates.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/mawaqit"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
USER_QS="$CONFIG_DIR/quickshell/caelestia"
SYS_QS="/etc/xdg/quickshell/caelestia"
CAELESTIA_CONFIG="$CONFIG_DIR/caelestia"

if [[ ! -f "$SRC/MawaqitCard.qml" || ! -f "$SRC/MawaqitService.qml" ]]; then
    echo "error: cannot find MawaqitCard.qml and MawaqitService.qml in $SRC" >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "error: python3 is required" >&2
    exit 1
fi

# Use the user shell config if present; otherwise seed it from the system
# install (Caelestia's documented way to make local changes).
if [[ ! -f "$USER_QS/shell.qml" ]]; then
    if [[ ! -f "$SYS_QS/shell.qml" ]]; then
        echo "error: Caelestia shell not found in $SYS_QS" >&2
        exit 1
    fi
    echo "Seeding user shell config from $SYS_QS ..."
    mkdir -p "$USER_QS"
    cp -r "$SYS_QS/." "$USER_QS/"
    touch "$USER_QS/.mawaqit-copy"
fi

backup_once() {
    local f="$1"
    if [[ -f "$f" && ! -f "$f.mawaqit-bak" ]]; then
        cp -a "$f" "$f.mawaqit-bak"
        echo "Backup: $f.mawaqit-bak"
    fi
}

echo "Installing Mawaqit files ..."
mkdir -p "$USER_QS/modules/mawaqit" "$USER_QS/services"
if [[ ! -f "$USER_QS/.mawaqit-installed" ]]; then
    backup_once "$USER_QS/modules/mawaqit/MawaqitCard.qml"
    backup_once "$USER_QS/services/MawaqitService.qml"
    touch "$USER_QS/.mawaqit-installed"
fi
cp "$SRC/MawaqitCard.qml" "$USER_QS/modules/mawaqit/MawaqitCard.qml"
cp "$SRC/MawaqitService.qml" "$USER_QS/services/MawaqitService.qml"

if [[ ! -f "$CAELESTIA_CONFIG/mawaqit.json" ]]; then
    mkdir -p "$CAELESTIA_CONFIG"
    python3 - "$SRC/mawaqit.json.example" "$CAELESTIA_CONFIG/mawaqit.json" <<'PY'
import json, sys
src, dst = sys.argv[1], sys.argv[2]
with open(src) as f:
    data = json.load(f)
data.pop("_comment", None)
with open(dst, "w") as f:
    json.dump(data, f, indent=4)
    f.write("\n")
PY
    echo "Created $CAELESTIA_CONFIG/mawaqit.json"
else
    echo "Keeping existing $CAELESTIA_CONFIG/mawaqit.json"
fi

# ── Start MawaqitService at shell init ─────────────────────────────────────
SL="$USER_QS/modules/ServiceLoader.qml"
backup_once "$SL"
if grep -q "MawaqitService;" "$SL"; then
    echo "Already patched: $SL"
else
    python3 - "$SL" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
anchor = "        Notifs;\n"
if anchor not in s:
    sys.exit("ServiceLoader.qml layout changed; start MawaqitService manually")
s = s.replace(anchor, anchor + "        MawaqitService;\n", 1)
open(p, "w").write(s)
PY
    echo "Patched $SL"
fi

# ── Show the Mawaqit card in the sidebar ───────────────────────────────────
SC="$USER_QS/modules/sidebar/Content.qml"
backup_once "$SC"
if grep -q "MawaqitCard" "$SC"; then
    echo "Already patched: $SC"
else
    python3 - "$SC" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
if "import qs.modules.mawaqit" not in s:
    s = s.replace("import qs.services\n", "import qs.services\nimport qs.modules.mawaqit\n", 1)
anchor = "        StyledRect {\n            Layout.fillWidth: true\n            Layout.fillHeight: true"
card = """        MawaqitCard {
            Layout.fillWidth: true
            service: MawaqitService
        }

"""
if anchor not in s:
    sys.exit("sidebar/Content.qml layout changed; add MawaqitCard manually")
s = s.replace(anchor, card + anchor, 1)
open(p, "w").write(s)
PY
    echo "Patched $SC"
fi

echo
echo "Done. Restart the shell (or reload Caelestia) and open the sidebar."
echo "Settings: $CAELESTIA_CONFIG/mawaqit.json (or the gear button in the card)."
