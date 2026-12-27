#!/usr/bin/env python3
"""Install a local DMS greeter override with an overlapping gold/moss clock."""
import os
import shutil
import sys

SRC = "/usr/share/quickshell/dms-greeter"
CACHE = "/var/cache/dms-greeter"
CFG = os.path.join(CACHE, ".config")
DST = os.path.join(CFG, "quickshell", "dms-greeter")

CLOCK_BLOCK = '''            Item {
                id: clockContainer

                width: parent.width
                height: overlapClock.height

                Item {
                    id: overlapClock

                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.max(hoursRow.width, minutesRow.width)
                    height: minutesRow.y + minutesRow.height

                    readonly property string fullTimeStr: {
                        const format = GreetdSettings.getEffectiveTimeFormat();
                        return systemClock.date.toLocaleTimeString(I18n.locale(), format);
                    }
                    readonly property var timeParts: fullTimeStr.split(':')
                    readonly property string hours: (timeParts[0] || "00").padStart(2, "0")
                    readonly property string minutes: (timeParts[1] || "00").padStart(2, "0")
                    readonly property string ampm: {
                        const match = fullTimeStr.match(/\\s*(AM|PM|am|pm)$/i);
                        return match ? match[0].trim() : "";
                    }

                    Item {
                        id: hoursRow

                        anchors.horizontalCenter: parent.horizontalCenter
                        width: hoursFace.implicitWidth
                        height: hoursFace.implicitHeight

                        StyledText {
                            x: 7
                            y: 7
                            text: overlapClock.hours
                            font.pixelSize: 176
                            font.weight: Font.Black
                            color: "#7eab6a"
                        }
                        StyledText {
                            id: hoursFace
                            text: overlapClock.hours
                            font.pixelSize: 176
                            font.weight: Font.Black
                            color: "#e8a33d"
                        }
                    }

                    Item {
                        id: minutesRow

                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.horizontalCenterOffset: 14
                        y: hoursRow.height - 62
                        width: minutesFace.implicitWidth
                        height: minutesFace.implicitHeight

                        StyledText {
                            x: 7
                            y: 7
                            text: overlapClock.minutes
                            font.pixelSize: 176
                            font.weight: Font.Black
                            color: "#7eab6a"
                        }
                        StyledText {
                            id: minutesFace
                            text: overlapClock.minutes
                            font.pixelSize: 176
                            font.weight: Font.Black
                            color: "#e8a33d"
                        }
                    }

                    StyledText {
                        visible: overlapClock.ampm !== ""
                        anchors.right: minutesRow.right
                        anchors.bottom: minutesRow.bottom
                        anchors.bottomMargin: 18
                        text: overlapClock.ampm
                        font.pixelSize: 28
                        font.weight: Font.DemiBold
                        color: "#e8a33d"
                    }
                }
            }

'''

KILL_SCRIPT = '''#!/bin/sh
# Stop the duplicate /usr/share greeter started by the stock greetd config,
# while keeping the patched local greeter alive.
for d in /proc/[0-9]*; do
  pid=${d#/proc/}
  comm=$(cat "$d/comm" 2>/dev/null) || continue
  case "$comm" in
    quickshell|qs) ;;
    *) continue ;;
  esac
  cmd=$(tr '\\0' ' ' < "$d/cmdline" 2>/dev/null) || continue
  case "$cmd" in
    *" -p /usr/share/quickshell/dms-greeter"*) ;;
    *) continue ;;
  esac
  ppid=$(awk '{print $4}' "$d/stat" 2>/dev/null)
  if [ -n "$ppid" ] && [ -r "/proc/$ppid/cmdline" ]; then
    pcmd=$(tr '\\0' ' ' < "/proc/$ppid/cmdline" 2>/dev/null)
    case "$pcmd" in
      *"/usr/share/quickshell/dms-greeter"*) kill -9 "$ppid" 2>/dev/null ;;
    esac
  fi
  kill -9 "$pid" 2>/dev/null
done
'''

DMS_GREETER_QML = '''import QtQuick
import Quickshell
import qs.Modules.Greetd

Scope {
    id: root

    Component.onCompleted: {
        Quickshell.execDetached(["sh", "-c", "sleep 1; %s/kill-system-greeter.sh; sleep 1; %s/kill-system-greeter.sh"])
    }

    GreeterSurface {}
}
''' % (DST, DST)


def link_entry(src, dst):
    if not os.path.lexists(dst):
        os.symlink(src, dst)


def ensure_config_dir():
    if os.path.isdir(CFG) and os.access(CFG, os.W_OK):
        return
    if not os.path.isdir(CFG):
        os.makedirs(CFG, exist_ok=True)
        os.chmod(CFG, 0o2775)
        return
    orig = os.path.join(CACHE, ".config.orig")
    if os.path.exists(orig):
        shutil.rmtree(orig)
    os.rename(CFG, orig)
    os.makedirs(CFG, exist_ok=True)
    os.chmod(CFG, 0o2775)
    for root, dirs, files in os.walk(orig):
        rel = os.path.relpath(root, orig)
        out = CFG if rel == "." else os.path.join(CFG, rel)
        os.makedirs(out, exist_ok=True)
        os.chmod(out, 0o2775)
        for name in dirs:
            path = os.path.join(out, name)
            os.makedirs(path, exist_ok=True)
            os.chmod(path, 0o2775)
        for name in files:
            src_path = os.path.join(root, name)
            dst_path = os.path.join(out, name)
            shutil.copyfile(src_path, dst_path)
            os.chmod(dst_path, 0o664)


if not os.path.isdir(SRC) or not os.path.isdir(CACHE):
    print("DMS greeter source/cache not found; skipped greeter clock override.")
    sys.exit(0)
if not os.access(CACHE, os.W_OK):
    print("Greeter cache not writable; skipped greeter clock override (add user to greeter group).")
    sys.exit(0)

ensure_config_dir()
os.makedirs(DST, exist_ok=True)
os.makedirs(os.path.join(DST, "Modules"), exist_ok=True)
for name in os.listdir(SRC):
    if name in ("Modules", "shell.qml", "DMSGreeter.qml"):
        continue
    link_entry(os.path.join(SRC, name), os.path.join(DST, name))

shutil.copyfile(os.path.join(SRC, "shell.qml"), os.path.join(DST, "shell.qml"))
with open(os.path.join(DST, "DMSGreeter.qml"), "w", encoding="utf-8") as handle:
    handle.write(DMS_GREETER_QML)

mod_src = os.path.join(SRC, "Modules")
mod_dst = os.path.join(DST, "Modules")
for name in os.listdir(mod_src):
    if name == "Greetd":
        continue
    link_entry(os.path.join(mod_src, name), os.path.join(mod_dst, name))

greet_src = os.path.join(mod_src, "Greetd")
greet_dst = os.path.join(mod_dst, "Greetd")
os.makedirs(greet_dst, exist_ok=True)
for name in os.listdir(greet_src):
    if name == "GreeterContent.qml":
        continue
    link_entry(os.path.join(greet_src, name), os.path.join(greet_dst, name))

with open(os.path.join(greet_src, "GreeterContent.qml"), encoding="utf-8") as handle:
    text = handle.read()
start_marker = "            Item {\n                id: clockContainer"
end_marker = "            StyledText {\n                id: dateText"
try:
    start = text.index(start_marker)
    end = text.index(end_marker, start)
except ValueError:
    print("Greeter clock block not found; skipped clock patch.")
    sys.exit(0)
text = text[:start] + CLOCK_BLOCK + text[end:]
with open(os.path.join(greet_dst, "GreeterContent.qml"), "w", encoding="utf-8") as handle:
    handle.write(text)

kill_path = os.path.join(DST, "kill-system-greeter.sh")
with open(kill_path, "w", encoding="utf-8") as handle:
    handle.write(KILL_SCRIPT)
os.chmod(kill_path, 0o755)
print("Greeter clock override installed at", DST)
