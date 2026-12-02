#!/usr/bin/env python3
"""Report NVIDIA device and process telemetry as JSON."""
import csv
import json
import subprocess


def smi(*args):
    return subprocess.run(["nvidia-smi", *args], capture_output=True,
                          text=True, check=True, timeout=4).stdout


def number(value):
    return int(value) if value.isdecimal() else None


def processes():
    output = smi("pmon", "-c", "1", "-s", "um")
    result = []
    columns = []
    for line in output.splitlines():
        if line.startswith("#"):
            header = line[1:].split()
            if header[:3] == ["gpu", "pid", "type"]:
                columns = header
            continue
        if not columns:
            continue
        fields = line.split(None, len(columns) - 1)
        row = dict(zip(columns, fields))
        gpu, pid = row.get("gpu", ""), row.get("pid", "")
        if not gpu.isdecimal() or not pid.isdecimal():
            continue
        result.append(dict(gpu=int(gpu), pid=int(pid), kind=row.get("type", "—"),
                           usage=number(row.get("sm", "")), memory=number(row.get("fb", "")),
                           name=row.get("command", "Unknown")))
    return result


def compute_processes(devices):
    output = smi("--query-compute-apps=gpu_uuid,pid,process_name,used_gpu_memory",
                 "--format=csv,noheader,nounits")
    indices = {device["uuid"]: device["index"] for device in devices}
    return [
        dict(gpu=indices.get(uuid), pid=int(pid), kind="C", usage=None, memory=number(memory), name=name)
        for uuid, pid, name, memory in (tuple(field.strip() for field in row) for row in csv.reader(output.splitlines()) if len(row) == 4)
        if pid.isdecimal()
    ]


def main():
    try:
        output = smi("--query-gpu=index,uuid,name,utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw",
                     "--format=csv,noheader,nounits")
        devices = []
        for index, uuid, name, usage, used, total, temp, power in csv.reader(output.splitlines(), skipinitialspace=True):
            devices.append(dict(index=int(index), uuid=uuid, name=name, usage=number(usage),
                                used=number(used), total=number(total), temp=number(temp),
                                power=power if power.replace(".", "", 1).isdigit() else ""))
    except (OSError, subprocess.SubprocessError, ValueError):
        print(json.dumps({"error": "NVIDIA telemetry is unavailable", "devices": [], "processes": []}))
        return

    try:
        rows = processes()
        source = "graphics + compute"
        if not rows and any(device["usage"] for device in devices):
            rows = compute_processes(devices)
            source = "compute only"
    except (OSError, subprocess.SubprocessError, ValueError):
        try:
            rows = compute_processes(devices)
            source = "compute only"
        except (OSError, subprocess.SubprocessError, ValueError):
            rows, source = [], "unavailable"
    rows.sort(key=lambda row: (-(row["memory"] or 0), -(row["usage"] or 0), row["pid"]))
    print(json.dumps({"devices": devices, "processes": rows, "source": source}))


if __name__ == "__main__":
    main()
