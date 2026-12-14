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

# Apps started as root with root's environment (File Browser (Root)) read root's dconf, which lacks the toggle key.
# dconf first looks for $XDG_RUNTIME_DIR/dconf/profile (its launcher uses /run/user/0): give root
# the normal profile plus a one-key database as a lower layer, kept up to date by a defaultuser service
# (root-sync.sh), so root sees the toggle (read at app start) and nothing else of defaultuser's settings.
install -D -m 755 "$HERE/root-sync.sh" /usr/libexec/notchband/root-sync.sh
install -D -m 644 "$HERE/notchband-root-sync.service" /usr/lib/systemd/user/notchband-root-sync.service
mkdir -p /etc/systemd/user/user-session.target.wants
ln -sf /usr/lib/systemd/user/notchband-root-sync.service /etc/systemd/user/user-session.target.wants/
P=/etc/dconf/notchband-root.profile
awk '{ print } /^user-db:/ { print "file-db:/home/defaultuser/.local/share/notchband/root.db" }' /etc/dconf/profile/user > "$P"
chmod 644 "$P"
printf '%s\n' "# notchband: dconf profile for apps started as root" \
    "d /run/user/0 0700 root root -" "d /run/user/0/dconf 0700 root root -" \
    "L+ /run/user/0/dconf/profile - - - - $P" > /etc/tmpfiles.d/notchband-root-dconf.conf
systemd-tmpfiles --create /etc/tmpfiles.d/notchband-root-dconf.conf
echo "root dconf profile installed"

python3 "$HERE/silica_patch.py" install
