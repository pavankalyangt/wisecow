#!/usr/bin/env bash
# System health monitor: checks CPU, memory, disk and process count.
# Alerts go to the console and a log file. Thresholds can be overridden via env vars.
CPU_T=${CPU_T:-80}; MEM_T=${MEM_T:-80}; DISK_T=${DISK_T:-80}; PROC_T=${PROC_T:-300}
LOG="${LOG:-./system_health.log}"

ts() { date '+%F %T'; }
alert() { echo "$(ts) [ALERT] $1" | tee -a "$LOG"; }

# CPU: sample /proc/stat twice, 1 second apart
read -r _ u1 n1 s1 i1 w1 x1 y1 _ < /proc/stat
sleep 1
read -r _ u2 n2 s2 i2 w2 x2 y2 _ < /proc/stat
idle=$(( (i2 + w2) - (i1 + w1) ))
total=$(( (u2+n2+s2+i2+w2+x2+y2) - (u1+n1+s1+i1+w1+x1+y1) ))
cpu=$(( total > 0 ? 100 * (total - idle) / total : 0 ))

mem=$(free | awk '/Mem:/ {printf "%d", ($2-$7)/$2*100}')
disk=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
procs=$(ps -e --no-headers | wc -l)

[ "$cpu"   -gt "$CPU_T"  ] && alert "CPU usage high: ${cpu}% (threshold ${CPU_T}%)"
[ "$mem"   -gt "$MEM_T"  ] && alert "Memory usage high: ${mem}% (threshold ${MEM_T}%)"
[ "$disk"  -gt "$DISK_T" ] && alert "Disk usage high: ${disk}% (threshold ${DISK_T}%)"
[ "$procs" -gt "$PROC_T" ] && alert "Too many processes: ${procs} (threshold ${PROC_T})"

echo "$(ts) [INFO] cpu=${cpu}% mem=${mem}% disk=${disk}% procs=${procs}" | tee -a "$LOG"
