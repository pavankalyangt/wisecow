#!/usr/bin/env python3
"""System health monitor (works on Windows, Linux and macOS).
Checks CPU, memory, disk and process count. Alerts go to the console and a log file.
Requires: pip install psutil
"""
import os
import sys
import datetime
import psutil

CPU_T = int(os.getenv("CPU_T", 80))
MEM_T = int(os.getenv("MEM_T", 80))
DISK_T = int(os.getenv("DISK_T", 80))
PROC_T = int(os.getenv("PROC_T", 300))
LOG = os.getenv("LOG", "system_health.log")
DISK_PATH = os.path.abspath(os.sep)  # C:\ on Windows, / on Linux


def log(level, msg):
    line = f"{datetime.datetime.now():%Y-%m-%d %H:%M:%S} [{level}] {msg}"
    print(line)
    with open(LOG, "a", encoding="utf-8") as f:
        f.write(line + "\n")


def main():
    cpu = psutil.cpu_percent(interval=1)
    mem = psutil.virtual_memory().percent
    disk = psutil.disk_usage(DISK_PATH).percent
    procs = len(psutil.pids())

    alerts = 0
    for name, value, limit, unit in [
        ("CPU usage", cpu, CPU_T, "%"),
        ("Memory usage", mem, MEM_T, "%"),
        ("Disk usage", disk, DISK_T, "%"),
        ("Running processes", procs, PROC_T, ""),
    ]:
        if value > limit:
            log("ALERT", f"{name} high: {value}{unit} (threshold {limit}{unit})")
            alerts += 1

    log("INFO", f"cpu={cpu}% mem={mem}% disk={disk}% procs={procs}")
    sys.exit(1 if alerts else 0)


if __name__ == "__main__":
    main()