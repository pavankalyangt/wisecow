#!/usr/bin/env bash
# Generates a self-signed cert and stores it as the Kubernetes TLS secret "wisecow-tls".
set -euo pipefail
HOST="${1:-wisecow.local}"
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt -subj "/CN=${HOST}" -addext "subjectAltName=DNS:${HOST}"
kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key \
  --dry-run=client -o yaml | kubectl apply -f -
rm -f tls.key tls.crt
echo "Secret wisecow-tls created for ${HOST}"
