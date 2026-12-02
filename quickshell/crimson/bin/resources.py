#!/usr/bin/env python3
"""Sample Linux CPU and memory counters for the CRIMSON details panels."""
import json
import os
from pathlib import Path
import sys
import time

PROC = Path("/proc")
PAGE_KIB = os.sysconf("SC_PAGE_SIZE") // 1024
TICKS_PER_SEC = os.sysconf("SC_CLK_TCK")


def cpu_counters():
    result = {}
    for line in (PROC / "stat").read_text().splitlines():
        fields = line.split()
        if not fields or not fields[0].startswith("cpu"):
            break
        ticks = tuple(map(int, fields[1:9]))
        if len(ticks) == 8:
            result[fields[0]] = (sum(ticks), ticks[3] + ticks[4])
    return result


def busy(before, after):
    total = after[0] - before[0]
    idle = after[1] - before[1]
    return round(100 * min(1, max(0, 1 - idle / total)), 1) if total > 0 else 0


def process_rows():
    result = {}
    for folder in PROC.iterdir():
        if not folder.name.isdecimal():
            continue
        try:
            text = (folder / "stat").read_text(errors="replace")
            opening, closing = text.index("("), text.rindex(")")
            name = text[opening + 1:closing]
            fields = text[closing + 1:].split()
            # Fields after comm start at field 3 (state).
            rss = int(fields[21])
            if rss <= 0:
                continue
            pid = int(folder.name)
            started = int(fields[19])
            ticks = int(fields[11]) + int(fields[12])
        except (OSError, ValueError, IndexError):
            continue
        result[(pid, started)] = dict(pid=pid, name=name, ticks=ticks, rss=rss * PAGE_KIB)
    return result


def cpu_details():
    start = time.monotonic()
    baseline = cpu_counters()
    previous = process_rows()
    time.sleep(0.38)
    current = cpu_counters()
    rows = process_rows()
    elapsed = max(0.001, time.monotonic() - start)
    processes = []
    for key, row in rows.items():
        if key not in previous:
            continue
        ticks = row["ticks"] - previous[key]["ticks"]
        if ticks > 0:
            processes.append(dict(pid=row["pid"], name=row["name"],
                                  value=round(100 * ticks / (elapsed * TICKS_PER_SEC), 1)))
    processes.sort(key=lambda row: (-row["value"], row["pid"]))
    label = next((line.partition(":")[2].strip()
                  for line in (PROC / "cpuinfo").read_text().splitlines()
                  if line.startswith("model name")), "Processor")
    return dict(title=label, usage=busy(baseline["cpu"], current["cpu"]),
                threads=[dict(name=key[3:], value=busy(baseline[key], value))
                         for key, value in current.items() if key != "cpu" and key in baseline],
                load=[round(value, 2) for value in os.getloadavg()], processes=processes[:30])


def ram_details():
    memory = {}
    for line in (PROC / "meminfo").read_text().splitlines():
        key, _, tail = line.partition(":")
        memory[key] = int(tail.split()[0])
    total = memory["MemTotal"]
    available = memory["MemAvailable"]
    cache = max(0, memory.get("Cached", 0) + memory.get("SReclaimable", 0) - memory.get("Shmem", 0))
    swap = memory.get("SwapTotal", 0)
    rows = sorted(process_rows().values(), key=lambda row: (-row["rss"], row["pid"]))
    return dict(title="Physical memory", total=total, used=total - available, available=available,
                cache=cache, swap=swap, swapUsed=swap - memory.get("SwapFree", 0),
                processes=[dict(pid=row["pid"], name=row["name"], value=row["rss"]) for row in rows[:30]])


if __name__ == "__main__":
    try:
        print(json.dumps(cpu_details() if sys.argv[1] == "cpu" else ram_details()))
    except (OSError, ValueError, KeyError, IndexError):
        print(json.dumps({"error": "System telemetry is unavailable", "processes": []}))
