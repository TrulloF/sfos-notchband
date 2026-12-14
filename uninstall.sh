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
rm -f /etc/tmpfiles.d/notchband-root-dconf.conf /etc/dconf/notchband-root.profile
[ -L /run/user/0/dconf/profile ] && rm -f /run/user/0/dconf/profile
rm -f /etc/systemd/user/user-session.target.wants/notchband-root-sync.service \
    /usr/lib/systemd/user/notchband-root-sync.service
rm -rf /usr/libexec/notchband /home/defaultuser/.local/share/notchband
echo "root dconf profile removed"

python3 "$(cd "$(dirname "$0")" && pwd)/silica_patch.py" uninstall
