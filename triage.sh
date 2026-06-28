#!/usr/bin/env bash
# triage.sh — the four-question OS triage pass for Chapter 2.
# Asks the OS its own four questions: CPU, memory, storage, services.
# Read-only and safe. Run it BEFORE you read an application log.
#
#   bash triage.sh
#
set -euo pipefail

line() { printf '\n=== %s ===\n' "$1"; }

line "1. CPU — load average and top CPU consumers"
# Load average vs core count: near core-count = healthy; far above = backlog.
uptime
echo "cores: $(nproc)"
ps -eo pid,stat,pcpu,pmem,rss,comm --sort=-pcpu 2>/dev/null | head -n 8

line "2. MEMORY — usage and top RSS consumers (watch for OOM risk)"
free -h
ps -eo pid,stat,pcpu,pmem,rss,comm --sort=-rss 2>/dev/null | head -n 8
# Any recent OOM kills? (root may be needed for dmesg)
echo "-- recent OOM-killer events (if any) --"
(dmesg -T 2>/dev/null || journalctl -k --no-pager 2>/dev/null) \
  | grep -i -E 'killed process|out of memory|oom' | tail -n 5 || true

line "3. STORAGE — is the disk the bottleneck? (high %util/await = yes)"
if command -v iostat >/dev/null 2>&1; then
  iostat -x 1 1 | awk 'NR<=7 || $0 ~ /[a-z]/'
else
  echo "iostat not installed (apt/dnf install sysstat). Falling back to df:"
  df -h --output=source,size,used,avail,pcent,target 2>/dev/null | head -n 8
fi
# Processes stuck in uninterruptible I/O wait (STAT 'D') are a storage tell:
echo "-- processes in D-state (uninterruptible I/O wait) --"
ps -eo pid,stat,comm | awk '$2 ~ /D/' || true

line "4. SERVICES — anything failed or crash-looping?"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --failed --no-legend --no-pager || true
  echo "(crash loops show 'activating (auto-restart)' in: systemctl status <unit>)"
else
  echo "systemd not present; check your service manager directly."
fi

echo
echo "Done. Four questions answered. Now — and only now — read the app log."
