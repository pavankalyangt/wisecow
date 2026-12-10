# Problem 2: Scripts

## 1. System Health Monitor (system_health.py)
Checks CPU, memory, disk and process count; prints and logs an [ALERT] when a threshold is exceeded.

    pip install psutil
    python system_health.py
    set CPU_T=-1 && python system_health.py     (forces an alert)

## 2. Application Health Checker (app_health.py)

    python app_health.py https://wisecow.local     (UP)
    python app_health.py http://localhost:9999     (DOWN)

2xx/3xx = UP; 4xx/5xx, timeouts and connection errors = DOWN.