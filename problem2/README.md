# Problem 2: Scripts

## 1. System Health Monitor (`system_health.sh`, Bash)
Checks CPU, memory, disk (/) and process count; prints and logs an `[ALERT]` when a threshold is exceeded.
```bash
./system_health.sh                         # default thresholds: 80/80/80/300
CPU_T=1 ./system_health.sh                 # force an alert to see it work
# cron: * * * * * /path/to/system_health.sh
```

## 2. Application Health Checker (`app_health.py`, Python, stdlib only)
```bash
python3 app_health.py http://localhost:4499     # UP
python3 app_health.py http://localhost:9999     # DOWN
python3 app_health.py https://wisecow.local     # self-signed certs accepted
```
2xx/3xx = UP; 4xx/5xx, timeouts and connection errors = DOWN. Exit code 0 only if everything is UP.
