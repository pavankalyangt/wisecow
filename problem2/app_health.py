#!/usr/bin/env python3
"""Application health checker: reports UP/DOWN based on the HTTP status code.

Usage: python3 app_health.py [URL ...]
Exit code: 0 if all URLs are UP, 1 otherwise.
"""
import sys
import urllib.request
import urllib.error
import ssl


def check(url, timeout=5, insecure=True):
    ctx = ssl._create_unverified_context() if insecure else None  # allow self-signed certs
    req = urllib.request.Request(url, headers={"User-Agent": "app-health-checker/1.0"})
    try:
        with urllib.request.urlopen(req, timeout=timeout, context=ctx) as r:
            code = r.status
    except urllib.error.HTTPError as e:   # server answered with 4xx/5xx
        return "DOWN", e.code
    except Exception as e:                # refused, timeout, DNS failure...
        return "DOWN", f"{type(e).__name__}: {e}"
    return ("UP" if 200 <= code < 400 else "DOWN"), code


if __name__ == "__main__":
    urls = sys.argv[1:] or ["http://localhost:4499"]
    all_up = True
    for u in urls:
        status, detail = check(u)
        print(f"{u} is {status} (detail: {detail})")
        all_up &= status == "UP"
    sys.exit(0 if all_up else 1)
