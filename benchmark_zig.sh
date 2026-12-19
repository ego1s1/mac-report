#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CPP_SRC="$SCRIPT_DIR/machine_report.cpp"
ZIG_SRC="$SCRIPT_DIR/machine_report.zig"
CPP_BIN="$SCRIPT_DIR/machine_report_cpp"
ZIG_BIN="$SCRIPT_DIR/machine_report_zig"
RUNS="${RUNS:-30}"
WARMUP="${WARMUP:-5}"

echo "=== Build ==="
clang++ -std=c++17 -O3 -march=native -flto -o "$CPP_BIN" "$CPP_SRC"
zig build-exe "$ZIG_SRC" -O ReleaseFast -fstrip -lc -femit-bin="$ZIG_BIN"
echo "cpp: $(du -h "$CPP_BIN" | awk '{print $1}')  zig: $(du -h "$ZIG_BIN" | awk '{print $1}')"
echo

python3 - "$CPP_BIN" "$ZIG_BIN" "$RUNS" "$WARMUP" << 'PY'
import subprocess, time, statistics, sys, os

cpp, zig, runs, warmup = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])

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
    # /usr/bin/time -l prints max RSS to stderr on macOS
    p = subprocess.run(['/usr/bin/time', '-l'] + cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    for line in p.stderr.splitlines():
        if 'maximum resident set size' in line:
            return int(line.strip().split()[0]) / 1024.0  # bytes -> KB
    return None

def report(name, times):
    print(f"{name}:")
    print(f"  runs:   {len(times)} (warmup {warmup})")
    print(f"  median: {statistics.median(times):.2f} ms")
    print(f"  mean:   {statistics.mean(times):.2f} ms")
    print(f"  min:    {min(times):.2f} ms")
    print(f"  max:    {max(times):.2f} ms")
    print(f"  stdev:  {statistics.pstdev(times):.2f} ms")

cpp_times = bench([cpp], runs, warmup)
zig_times = bench([zig], runs, warmup)

print("=== Execution Time (wall) ===")
report("baseline_cpp", cpp_times)
report("zig", zig_times)
speedup = statistics.median(cpp_times) / statistics.median(zig_times)
print(f"  speedup (median): {speedup:.2f}x")

print()
print("=== Max RSS (/usr/bin/time -l, one run) ===")
for name, cmd in [("baseline_cpp", [cpp]), ("zig", [zig])]:
    rss = rss_kb(cmd)
    if rss is not None:
        print(f"  {name}: {rss/1024:.2f} MB ({rss:.0f} KB)")
    else:
        print(f"  {name}: n/a")
PY
