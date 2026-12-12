#!/usr/bin/env bash
set -euo pipefail

if ! command -v stress-ng >/dev/null 2>&1; then
  echo "stress-ng is not installed."
  echo "On Amazon Linux 2023, try: sudo dnf install -y stress-ng"
  exit 1
fi

workers="$(nproc)"
duration="180s"

echo "Starting CPU stress test: ${workers} worker(s) for ${duration}."
echo "This test will stop automatically."
stress-ng --cpu "$workers" --timeout "$duration" --metrics-brief
echo "CPU stress test completed."
