#!/usr/bin/env bash
# Prints what a benchmark record must name: hardware, software and the measured commit.
set -euo pipefail
cd "$(dirname "$0")"

echo "commit: $(git rev-parse HEAD)$(git diff --quiet HEAD || echo ' (modified)')"
blood --version
clang --version | head -n 1
echo "kernel: $(uname -srm)"
echo "cpu: $(lscpu | sed -n 's/^Model name: *//p'), $(nproc) threads"
echo "memory: $(free -h | awk '/^Mem:/ {print $2}')"
echo "BLOOD_CPU: ${BLOOD_CPU:-default}"
