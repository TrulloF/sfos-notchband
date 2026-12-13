#!/bin/sh
# Removes the notch band and the toggle again. Run as root (devel-su).
F=/usr/share/lipstick-jolla-home-qt5/compositor.qml
if grep -q "notchband begin" "$F"; then
    sed -i '/notchband begin/,/notchband end/d' "$F"
    echo "band removed from compositor.qml"
fi
rm -f /usr/share/jolla-settings/entries/notchband.json
rm -rf /usr/share/jolla-settings/pages/notchband
echo "toggle removed"

python3 "$(cd "$(dirname "$0")" && pwd)/silica_patch.py" uninstall
