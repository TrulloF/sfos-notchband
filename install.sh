#!/bin/sh
# Adds the notch band to lipstick and the top-menu toggle. Run as root (devel-su).
# Safe to run again, e.g. after an OS update has replaced compositor.qml.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
F=/usr/share/lipstick-jolla-home-qt5/compositor.qml

if grep -q "notchband begin" "$F"; then
    echo "compositor.qml is already patched"
else
    cp -p "$F" "$F.notchband-orig"
    awk -v snip="$HERE/band.qml" '
        /^ *ApplicationCloseGestureHint \{/ && !done { while ((getline l < snip) > 0) print l; done = 1 }
        { print }
        END { if (!done) exit 3 }' "$F.notchband-orig" > "$F.notchband-new" || { echo "anchor not found, nothing changed"; rm -f "$F.notchband-new"; exit 1; }
    chmod 644 "$F.notchband-new"
    mv "$F.notchband-new" "$F"
    echo "compositor.qml patched (original saved as $F.notchband-orig)"
fi

install -D -m 644 "$HERE/notchband.json" /usr/share/jolla-settings/entries/notchband.json
install -D -m 644 "$HERE/EnableSwitch.qml" /usr/share/jolla-settings/pages/notchband/EnableSwitch.qml
echo "top-menu toggle installed"

python3 "$HERE/silica_patch.py" install
