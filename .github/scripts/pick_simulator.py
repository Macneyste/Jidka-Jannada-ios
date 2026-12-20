"""Print the UDID of an available iPhone simulator on the newest installed iOS runtime.

Reads `xcrun simctl list devices available --json` from stdin.
"""
import json
import sys


def runtime_version(identifier: str) -> tuple:
    marker = "SimRuntime.iOS-"
    if marker not in identifier:
        return ()
    return tuple(int(part) for part in identifier.split(marker, 1)[1].split("-") if part.isdigit())


def main() -> int:
    devices = json.load(sys.stdin)["devices"]
    best = None
    for runtime, entries in devices.items():
        version = runtime_version(runtime)
        if not version:
            continue
        for device in entries:
            if not device.get("isAvailable", True) or not device["name"].startswith("iPhone"):
                continue
            key = (version, device["name"])
            if best is None or key > best[0]:
                best = (key, device["udid"])
    if best is None:
        print("No available iPhone simulator found", file=sys.stderr)
        return 1
    print(best[1])
    return 0


if __name__ == "__main__":
    sys.exit(main())
