# sfos-notchband

Hides the notch of the Jolla C2 / J2 (Sailfish OS 5.2) behind a black band, switchable from the top menu ("Notch ausblenden"). Done as a small hand-made patch, without Patchmanager.

It also contains a second, independent fix that is always active: **safe remorse**. In stock Sailfish OS an interrupted remorse countdown ("Deleting" with a timer) carries out the action at once; with this patch it cancels it. See [Safe remorse](#safe-remorse) below.

Patches system files of Sailfish OS; use at your own risk, and run `install.sh` again after every OS update. Unofficial, not affiliated with Jolla.

## What it changes

1. **Lipstick** (`/usr/share/lipstick-jolla-home-qt5/compositor.qml`): `band.qml` is inserted after the AppLayer, between `// notchband begin/end` markers. It is a black rectangle of `Screen.topCutout.height` along the physical top edge, shown only while an app is open. It sits under the top menu, launcher and lock screen and fades with the app when swiping it away.
2. **Top menu toggle**: `notchband.json` and `EnableSwitch.qml` in `/usr/share/jolla-settings/`. The switch writes the dconf key `/desktop/lipstick-jolla-home/notchband/enabled`; everything follows it live, without a restart.
3. **Silica** (`silica_patch.py`, `/usr/lib64/qt5/qml/Sailfish/Silica`): while the band is on, portrait pages with the default `CutoutMode.AvoidLandscapeCutout` become `topCutout.height` shorter and move below the band (the same method Silica uses in landscape). PageHeader, DialogHeader, TabBar, the remorse bar (RemorsePopup) and the pull-down menu then skip their own cutout spacing, and the page-stack (swipe) indicators move down with the page. Some apps (e.g. harbour-dwd) give their page `anchors.fill: parent`, which blocks Silica's placement; while the band is on, that fill is dropped so these pages are shifted too (in portrait Silica gives them the same size). A page can opt out by declaring `property bool _notchBandKeepFill: true`. The setting is read once per app in `ApplicationWindow.qml`. Every edit must match exactly, otherwise nothing is written.

4. **Terminal** (fingerterm, `/usr/share/fingerterm/Main.qml`, also done by `silica_patch.py`): fingerterm already keeps its text below the notch, but its menu button sat in the top right corner under the band. While the band is on it moves down by the notch height. Skipped if fingerterm is not installed; restored by `uninstall.sh` like the Silica files.

5. **Paint** (harbour-paint, `pages/Paint.qml`, also done by `silica_patch.py`): its page fills the whole window and keeps doing so (`_notchBandKeepFill`). Instead the toolbar, its background, the layer name and the child-mode lock icon move down by the band height. The canvas keeps its size, so saved images are the same with and without the band. Skipped if Paint is not installed.

6. **Apps started as root with root's environment** (File Browser (Root), which runs `su -c` with `XDG_RUNTIME_DIR=/run/user/0`): they read root's dconf, where the toggle key is not set, so they were not shifted. dconf first reads `$XDG_RUNTIME_DIR/dconf/profile`, and that launcher uses `/run/user/0`. `install.sh` writes `/etc/dconf/notchband-root.profile` (the normal profile plus a one-key database as a lower `file-db` layer) and a tmpfiles rule (`/etc/tmpfiles.d/notchband-root-dconf.conf`) that links it there at every boot. The one-key database (`~/.local/share/notchband/root.db`) is rebuilt by the defaultuser service `notchband-root-sync.service` (`root-sync.sh`, `dconf watch`) whenever the toggle changes. Root apps see the toggle as it was when they started, and only that key: the rest of defaultuser's settings stay out, so e.g. File Browser (Root) keeps its standard ambience colour. After `uninstall.sh`, stop the service with `systemctl --user stop notchband-root-sync` (as defaultuser) or reboot. Not needed for root@tIDE: its launcher only calls setuid and keeps defaultuser's environment, so it reads defaultuser's dconf directly (toggle live, user ambience).

7. **Safe remorse** (`RemorsePopup.qml`, `RemorseItem.qml`, also done by `silica_patch.py`, always active): see [Safe remorse](#safe-remorse).

Not shifted: Android apps, WebView and other non-Silica apps, full-screen pages (video, images) and the home screen. On full-screen pages (`CutoutMode.FullScreen`) only the page-stack indicator moves below the band in portrait (Page property `_notchBandTop`, which ignores the cutout mode). Apps with full-screen content can read the dconf key themselves and lay out around the band, as the video players Flimmer and Mattscheibe do (margin of `Screen.topCutout.y + Screen.topCutout.height` on the band's side: left in Landscape, right in LandscapeInverted).

## Safe remorse

**The problem.** Sailfish OS asks for no confirmation before deleting. Instead it shows a remorse banner ("Deleting" with a countdown of a few seconds) that can be tapped to undo. In stock Silica (`RemorsePopup` and `RemorseItem`), the action does not wait for the countdown when it is interrupted: it is **carried out at once** when

- the page is left during the countdown (back swipe, or a new page pushed on top), or
- the banner is destroyed during the countdown: the app is closed, the page is removed, or the list entry the banner belongs to disappears (e.g. the list is refreshed).

So swiping back or closing the app, the usual ways of "getting out", delete the file, message or chat instead of keeping it. Several apps use the remorse timer as their only safety net.

**The fix.** `silica_patch.py` changes those two places in `RemorsePopup.qml` and `RemorseItem.qml`: an interruption now calls `cancel()` (or stops the countdown and emits `canceled`), exactly as if the user had tapped the banner. The action runs only when the countdown runs out, or when the user swipes the banner away to confirm it early. It applies to every Silica app, independent of the notch band switch.

**What still triggers.** Starting a second remorse on another entry of a grid (`GridItem`) still carries out the first one, as in stock Silica: the user has deliberately started a second delete.

**Tested** on the J2 (2026-12-22) with the apps installed there: system apps start their navigation inside the remorse callback, so they keep working; in Fernschreiber "Leave chat" no longer happens when the page is left during the countdown. `tools/test-safe-remorse.qml` interrupts both kinds of remorse in both ways and logs what ran.

Apps can rely on it only where this patch is installed; on a stock system the old behaviour applies. `uninstall.sh` restores the original files.

## Install

Copy the files to `~/notchband` on the phone, then:

```
ssh -t defaultuser@<phone> "devel-su sh /home/defaultuser/notchband/install.sh"
ssh defaultuser@<phone> "sh ~/notchband/restart-lipstick.sh"   # first install only; also restarts the app boosters
```

Then add "Notch ausblenden" in Settings → Top menu, and restart open apps.

`install.sh` can be run again at any time; files patched by an older version are patched again from their saved originals; rerun it after every OS update, which replaces the patched files.

## Uninstall

```
ssh -t defaultuser@<phone> "devel-su sh /home/defaultuser/notchband/uninstall.sh"
```

It removes the marked band lines and the toggle and restores the Silica backups (`*.notchband-orig-<silica version>`). If Silica was updated in the meantime, the files are already original and are left alone. Restart lipstick afterwards.

## Testing a Silica change before installing

`tools/test.qml` runs with `qmlscene` against a patched copy of the Silica module (`QML2_IMPORT_PATH`), so a mistake cannot break the installed apps or the home screen. It logs the page position and margins. `tools/test-indicator.qml` pushes a second page and logs where the back indicator sits (`tools/test-indicator-fullscreen.qml` does the same for a `CutoutMode.FullScreen` page); `tools/test-remorse.qml` logs the position of the remorse bar with the band on and off; `tools/test-fill.qml` compares a normal page with one that sets `anchors.fill` (start it from the folder that also holds `TestPage.qml`).

A patched copy is made on the phone as defaultuser with `mkdir -p ~/nbtest/Sailfish && cp -r /usr/lib64/qt5/qml/Sailfish/Silica ~/nbtest/Sailfish/` and `APP_ROOT=/nonexistent python3 silica_patch.py install ~/nbtest/Sailfish/Silica` (the copy includes the saved originals, so changed edits are applied to them; `APP_ROOT` skips the app patches). Run the test with the session environment imported, `QT_LOGGING_TO_CONSOLE=1 QML2_IMPORT_PATH=/home/defaultuser/nbtest qmlscene tools/<test>.qml`, and redirect the output to a file before grepping it. Delete `~/nbtest` afterwards.

Tested with sailfishsilica-qt5 1.2.157 and lipstick-jolla-home-qt5 1.27.18.4 (Sailfish OS 5.2.0.23).

## License

MIT (see `LICENSE`). The scripts edit Jolla's installed files on the phone; no Jolla files are part of this repository.
