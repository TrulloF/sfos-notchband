#!/bin/sh
# Runs as defaultuser (notchband-root-sync.service). Keeps a one-key dconf database with the notch band
# toggle for apps started as root, which read it through /etc/dconf/notchband-root.profile. Only this key
# is shared, so root apps keep their own look (e.g. the standard ambience colour of File Browser (Root)).
KEY=/desktop/lipstick-jolla-home/notchband/enabled
D=$HOME/.local/share/notchband
mkdir -p "$D/keys"

update() {
    v=$(dconf read "$KEY")
    [ "$v" = true ] || v=false
    printf '[desktop/lipstick-jolla-home/notchband]\nenabled=%s\n' "$v" > "$D/keys/notchband"
    dconf compile "$D/root.db.new" "$D/keys" && mv "$D/root.db.new" "$D/root.db"
}

update
dconf watch /desktop/lipstick-jolla-home/notchband/ | while read -r line; do update; done
