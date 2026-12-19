# mac-report

A small macOS system report CLI written in Zig.

It prints OS, kernel, user, CPU, load, disk, memory, last login, and uptime.

## Build

Requires Zig (tested with 0.17.1) on macOS.

```bash
zig build-exe machine_report.zig -O ReleaseFast -fstrip -lc -femit-bin=./machine_report_zig
```

## Run

```bash
./machine_report_zig
```

## Benchmark

`benchmark.sh` builds the Zig binary and measures wall-clock time (30 runs, 5 warmup) and max RSS.

```bash
./benchmark.sh
```

### Baseline vs Zig (measured)

Measured on macOS arm64 (Apple M2, macOS 27.4, Zig 0.17.1). Baseline was the previous C++ implementation (`clang++ -std=c++17 -O3 -march=native -flto`), measured with the same harness before removal.

| Metric | C++ baseline | Zig |
|---|---:|---:|
| Median wall time | 33.44 ms | 9.78 ms |
| Mean wall time | 33.91 ms | 9.84 ms |
| Min / max | 32.81 / 38.21 ms | 9.46 / 10.68 ms |
| Stdev | 1.24 ms | 0.28 ms |
| Max RSS | 4.98 MB | 1.95 MB |
| Binary size | 88 KB | 84 KB |

Median speedup: 3.42x.

The main difference is data collection. The C++ version spawned shell commands for OS version, uptime, last login, and DNS parsing. The Zig version reads sysctl/mach/getifaddrs/statfs/utmpx/boottime directly.

## Notes

- Output includes ANSI colors and Unicode block characters.
- DNS/network details are intentionally not shown.
- macOS only (uses macOS sysctl/mach/utmpx APIs).

## License

BSD 3-Clause. See `LICENSE`.
