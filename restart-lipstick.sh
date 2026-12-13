#!/bin/sh
# Run as defaultuser. Restarts the home screen and the app boosters that stop with it.
systemctl --user restart lipstick
sleep 3
systemctl --user start booster-browser@sailfish-browser booster-browser@jolla-email booster-silica-qt5 booster-silica-media booster-silica-media@jolla-camera booster-silica-media@jolla-camera-lockscreen 2>/dev/null
systemctl --user is-active lipstick
