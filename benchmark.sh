#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZIG_SRC="$SCRIPT_DIR/machine_report.zig"
ZIG_BIN="$SCRIPT_DIR/machine_report_zig"
RUNS="${RUNS:-30}"
WARMUP="${WARMUP:-5}"

echo "=== Build ==="
zig build-exe "$ZIG_SRC" -O ReleaseFast -fstrip -lc -femit-bin="$ZIG_BIN"
echo "binary: $(du -h "$ZIG_BIN" | awk '{print $1}')"
echo

python3 - "$ZIG_BIN" "$RUNS" "$WARMUP" << 'PY'
import subprocess, time, statistics, sys

zig, runs, warmup = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])

def bench(cmd, runs, warmup):
    for _ in range(warmup):
        subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
    times = []
    for _ in range(runs):
        t0 = time.perf_counter()
        r = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        t1 = time.perf_counter()
        if r.returncode != 0:
            raise SystemExit(f"command failed: {cmd} rc={r.returncode}")
        times.append((t1 - t0) * 1000.0)
    return times

def rss_kb(cmd):
    p = subprocess.run(['/usr/bin/time', '-l'] + cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    for line in p.stderr.splitlines():
        if 'maximum resident set size' in line:
            return int(line.strip().split()[0]) / 1024.0
    return None

times = bench([zig], runs, warmup)
print("=== Execution Time (wall) ===")
print(f"  runs:   {len(times)} (warmup {warmup})")
print(f"  median: {statistics.median(times):.2f} ms")
print(f"  mean:   {statistics.mean(times):.2f} ms")
print(f"  min:    {min(times):.2f} ms")
print(f"  max:    {max(times):.2f} ms")
print(f"  stdev:  {statistics.pstdev(times):.2f} ms")

rss = rss_kb([zig])
if rss is not None:
    print()
    print("=== Max RSS (/usr/bin/time -l, one run) ===")
    print(f"  {rss/1024:.2f} MB ({rss:.0f} KB)")
PY
