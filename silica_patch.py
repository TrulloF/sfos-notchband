#!/usr/bin/python3
# Notch band support for Silica pages. Run as root: python3 silica_patch.py install|uninstall [root_dir]
# Every edit must match its expected count, otherwise nothing is written.
import os, re, shutil, subprocess, sys

ROOT = sys.argv[2] if len(sys.argv) > 2 else "/usr/lib64/qt5/qml/Sailfish/Silica"
TAG = "// notchband"
KEY = "/desktop/lipstick-jolla-home/notchband/enabled"
NOT_SHIFTED = "!({p}._notchBandMargin > 0)"

EDITS = {
    "ApplicationWindow.qml": [
        (r'(import "private" as PrivatePath\n)',
         r'\1import Nemo.Configuration 1.0 as NotchBandConfig ' + TAG + '\n', 1),
        (r'(\n    property int defaultPageCutoutMode: CutoutMode\.AvoidLandscapeCutout\n)',
         r'\1    property bool _notchBandEnabled: _notchBandSetting.value === true ' + TAG + '\n'
         r'    property QtObject _notchBandSetting: NotchBandConfig.ConfigurationValue { key: "' + KEY
         + r'"; defaultValue: false } ' + TAG + '\n', 1),
    ],
    "Page.qml": [
        (r'(\n    property int cutoutMode: __silica_applicationwindow_instance\.defaultPageCutoutMode\n)',
         r'\1    readonly property real _notchBandMargin: (__silica_applicationwindow_instance._notchBandEnabled === true'
         r' && (cutoutMode & CutoutMode.AvoidLandscapeCutout) && Screen.hasCutouts) ? Screen.topCutout.height : 0 '
         + TAG + '\n', 1),
        (r"(name: 'Portrait'\n(?:.*\n){0,10}?)( +)height: page\._verticalDimension\n +verticalCenterOffset: 0\n",
         r'\1\2height: page._verticalDimension - page._notchBandMargin ' + TAG + '\n'
         r'\2verticalCenterOffset: page._notchBandMargin / 2 ' + TAG + '\n', 1),
    ],
    "PageHeader.qml": [
        (r'(property int _minimumTopMargin: \(page && page\.orientation == Orientation\.Portrait)\)',
         r'\1 && ' + NOT_SHIFTED.format(p="page") + ') ' + TAG, 1),
    ],
    "DialogHeader.qml": [
        (r'\(dialog\.orientation == Orientation\.Portrait\)\n',
         r'(dialog.orientation == Orientation.Portrait && ' + NOT_SHIFTED.format(p="dialog") + ') ' + TAG + '\n', 1),
        (r'(verticalCenterOffset: dialog\.orientation == Orientation\.Portrait)\n',
         r'\1 && ' + NOT_SHIFTED.format(p="dialog") + ' ' + TAG + '\n', 2),
    ],
    "private/TabBar.qml": [
        (r'(&& _tabView\._page\.orientation == Orientation\.Portrait)\n',
         r'\1 && ' + NOT_SHIFTED.format(p="_tabView._page") + ' ' + TAG + '\n', 1),
    ],
    "private/PageStackIndicator.qml": [
        (r'(\n +\? root\._effectiveHeight : )0(\n    \} \])',
         r'\1(_page && _page.orientation == Orientation.Portrait && _page._notchBandMargin > 0'
         r' ? _page._notchBandMargin : 0) ' + TAG + r'\2', 1),
    ],
    "private/PulleyMenuBase.qml": [
        (r'(_isPullDownMenu && Screen\.hasCutouts && _page && _page\.isPortrait)\)',
         r'\1 && ' + NOT_SHIFTED.format(p="_page") + ') ' + TAG, 1),
    ],
}

def version():
    try:
        return subprocess.check_output(["rpm", "-q", "--qf", "%{VERSION}-%{RELEASE}", "sailfishsilica-qt5"]).decode()
    except Exception:
        return "unknown"

def backup_name(path):
    return path + ".notchband-orig-" + version()

def install():
    new = {}
    for rel, edits in EDITS.items():
        path = os.path.join(ROOT, rel)
        text = open(path, newline="").read()
        if "notchband" in text:
            print("already patched:", rel)
            continue
        for pattern, repl, count in edits:
            text, n = re.subn(pattern, repl, text)
            if n != count:
                sys.exit("edit did not match in %s (%d of %d): %s\nnothing changed" % (rel, n, count, pattern))
        new[path] = text
    for path, text in new.items():
        if not os.path.exists(backup_name(path)):
            shutil.copy2(path, backup_name(path))
        tmp = path + ".notchband-new"
        with open(tmp, "w", newline="\n") as f:
            f.write(text)
        shutil.copymode(path, tmp)
        os.replace(tmp, path)
        print("patched:", os.path.relpath(path, ROOT))

def uninstall():
    for rel in EDITS:
        path = os.path.join(ROOT, rel)
        b = backup_name(path)
        if "notchband" not in open(path).read():
            continue
        if os.path.exists(b):
            shutil.copy2(b, path)
            print("restored:", rel)
        else:
            print("no backup for this Silica version, left alone:", rel)

{"install": install, "uninstall": uninstall}[sys.argv[1]]()
