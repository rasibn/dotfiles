"""Hold-to-dictate for Hex: hold the key to record, release to transcribe.

keyd maps Right Alt to F13 (so apps never see a lone Alt press); this
watches every keyboard that has F13 and runs `hex dictation start/stop`.
"""

import selectors
import subprocess
import time

import evdev
from evdev import ecodes

KEY = ecodes.KEY_F13
RESCAN_SECONDS = 3


def hex_cmd(action):
    subprocess.Popen(["hex", "dictation", action])


def keyboards():
    found = {}
    for path in evdev.list_devices():
        try:
            dev = evdev.InputDevice(path)
        except OSError:
            continue
        if KEY in dev.capabilities().get(ecodes.EV_KEY, []):
            found[path] = dev
        else:
            dev.close()
    return found


def main():
    sel = selectors.DefaultSelector()
    devices = {}
    held = False
    last_scan = 0.0
    while True:
        if time.monotonic() - last_scan > RESCAN_SECONDS:
            last_scan = time.monotonic()
            for path, dev in keyboards().items():
                if path in devices:
                    dev.close()
                    continue
                devices[path] = dev
                sel.register(dev, selectors.EVENT_READ)
        for key, _ in sel.select(timeout=RESCAN_SECONDS):
            dev = key.fileobj
            try:
                events = list(dev.read())
            except OSError:  # unplugged
                sel.unregister(dev)
                devices.pop(dev.path, None)
                dev.close()
                continue
            for ev in events:
                if ev.type != ecodes.EV_KEY or ev.code != KEY:
                    continue
                if ev.value == 1 and not held:
                    held = True
                    hex_cmd("start")
                elif ev.value == 0 and held:
                    held = False
                    hex_cmd("stop")


if __name__ == "__main__":
    main()
