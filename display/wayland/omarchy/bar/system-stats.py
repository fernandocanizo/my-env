#!/usr/bin/env python3
"""Emit a Quattro command widget's text and tooltip from local Linux metrics."""

import json
import os
from pathlib import Path

GIB = 1024**3


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return ""


def memory_gib(meminfo):
    fields = dict(line.split(":", 1) for line in meminfo.splitlines() if ":" in line)
    return tuple(int(fields[key].split()[0]) / 1024**2 for key in ("MemAvailable", "MemTotal"))


def cpu_temperature(hwmon=Path("/sys/class/hwmon"), thermal=Path("/sys/class/thermal")):
    candidates = []
    for sensor in hwmon.glob("hwmon*"):
        driver = read(sensor / "name")
        if driver not in {"coretemp", "k10temp", "zenpower"}:
            continue
        for label_path in sensor.glob("temp*_label"):
            label = read(label_path)
            if label.startswith("Package id") or label == "Tdie":
                rank = 0
            elif label == "Tctl":
                rank = 1
            elif label.startswith("Core "):
                rank = 2
            else:
                continue
            value = read(label_path.with_name(label_path.name.replace("_label", "_input")))
            if value.lstrip("-").isdigit():
                candidates.append((rank, int(value)))

    for zone in thermal.glob("thermal_zone*"):
        if read(zone / "type") in {"x86_pkg_temp", "cpu_thermal", "cpu-thermal"}:
            value = read(zone / "temp")
            if value.lstrip("-").isdigit():
                candidates.append((3, int(value)))

    if not candidates:
        return None
    best_rank = min(rank for rank, _ in candidates)
    return max(value for rank, value in candidates if rank == best_rank) / 1000


def main():
    load = os.getloadavg()
    ram_avail, ram_total = memory_gib(read(Path("/proc/meminfo")))
    disk = os.statvfs("/")
    disk_avail = disk.f_bavail * disk.f_frsize / GIB
    disk_total = disk.f_blocks * disk.f_frsize / GIB
    temp = cpu_temperature()

    values = [f"󰊚 {load[0]:.2f}", f"󰍛 {ram_avail:.1f}G", f"󰋊 {disk_avail:.0f}G"]
    if temp is not None:
        values.append(f" {temp:.0f}°C")
    tooltip = [
        f"Load average (1m / 5m / 15m): {' / '.join(f'{value:.2f}' for value in load)}",
        f"RAM: {ram_avail:.1f} GiB available / {ram_total:.1f} GiB total",
        f"Disk (/): {disk_avail:.1f} GiB available / {disk_total:.1f} GiB total",
        f"CPU temperature: {temp:.0f} °C" if temp is not None else "CPU temperature unavailable",
        "Click: Activity Monitor",
    ]
    print(json.dumps({"text": "  ·  ".join(values), "tooltip": "\n".join(tooltip)}))


if __name__ == "__main__":
    main()
