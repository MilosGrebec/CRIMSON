#!/usr/bin/env python3
"""Emit one small Linux telemetry sample for CRIMSON."""
import json
import shutil
import subprocess
from pathlib import Path


def network_status():
    if shutil.which("nmcli"):
        try:
            wifi = subprocess.run(
                ["nmcli", "-t", "-f", "WIFI", "radio"],
                capture_output=True, text=True, timeout=0.7, check=True,
            ).stdout.strip()
            devices = subprocess.run(
                ["nmcli", "-t", "-e", "no", "-f", "TYPE,STATE,CONNECTION", "device"],
                capture_output=True, text=True, timeout=0.7, check=True,
            ).stdout.splitlines()
            for kind in ("ethernet", "wifi", "wireguard"):
                for device in devices:
                    prefix = kind + ":connected:"
                    if device.startswith(prefix):
                        return device[len(prefix):], True, wifi == "enabled"
            return "", True, wifi == "enabled"
        except (OSError, subprocess.SubprocessError):
            pass
    for device in sorted(Path("/sys/class/net").glob("*")):
        try:
            if device.name != "lo" and (device / "operstate").read_text().strip() == "up":
                return device.name, False, False
        except OSError:
            continue
    return "", False, False


def main():
    with open("/proc/stat", encoding="ascii") as file:
        ticks = [int(token) for token in file.readline().split()[1:9]]
    with open("/proc/meminfo", encoding="ascii") as file:
        memory = {line.split(":")[0]: int(line.split()[1]) for line in file}
    total = memory["MemTotal"]
    used = total - memory["MemAvailable"]
    connection, manager, wifi = network_status()
    print(json.dumps({
        "cpu": [sum(ticks), ticks[3] + ticks[4]],
        "memory": round(100 * used / total),
        "used": round(used / 1048576, 1),
        "total": round(total / 1048576, 1),
        "connection": connection,
        "networkManager": manager,
        "wifi": wifi,
    }))


if __name__ == "__main__":
    main()
