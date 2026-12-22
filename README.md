# thermals

Terminal hardware telemetry and thermal monitor for Linux laptops.

## Features

- Real-time CPU monitoring: package temperature, per-core utilization, clock speeds, scaling governor, and thermal throttling status (cooling state plus kernel throttle counters).
- GPU monitoring: dedicated NVIDIA GPU (multi-GPU aware; temperature, power draw, core load, VRAM, fan, thermal slowdown, D3cold sleep detection) and integrated AMD/Intel graphics (edge/junction sensors, power, clock).
- Storage monitoring: NVMe/SATA drive temperatures (Composite + Sensor 1), cached thermal limits, and critical thresholds.
- Cooling and power: fan RPM, PWM duty and control mode, ACPI thermal zones with trip points, kernel cooling devices, battery percentage, charging status, wattage, cycle count, battery health (% of design capacity), charge limit and AC adapter state.
- Process tracking: top CPU-consuming processes with CPU and memory usage.
- **Thermal history sparklines**: rolling 120-sample trends for CPU/GPU temperature and load, rendered in the dashboard and plain output.
- **CPU stress test**: built-in zero-dependency all-core stress mode (`--stress`) with live temperatures, clock, load and throttle events, plus a summary report.
- **Tuning advisor**: read-only, ranked power/thermal recommendations with exact commands (governor, turbo/boost, energy-performance preference, platform profile, charge limit, fan PWM mode) — inspired by auto-cpufreq.
- **Full sensor explorer** (`--sensors`): every hwmon chip and channel (temperatures with crit/max/min, fans, PWM, voltages, power, current), thermal zones and cooling devices — like `sensors`, but in a single tool.
- **Prometheus export** (`--prometheus`): text exposition metrics for node_exporter's textfile collector or any scraper.
- **Configurable thresholds & units**: `--warn` / `--crit` thresholds, Celsius/Fahrenheit display, and an optional config file.
- **Alerting & logging**: notify-send desktop alerts with cooldown, terminal bell, custom `--on-alert` hook, CSV logging, and JSON output for scripting.
- **Performance benchmark**: `--benchmark` enforces per-poll collection and render latency budgets.
- Flexible modes: interactive live dashboard, compact view, single snapshot, JSON output, CSV logging.

## Requirements

- Linux kernel 5.x+
- Python 3.8+
- psutil
- rich
- lm-sensors (optional, for additional hardware support)
- nvidia-smi (optional, for discrete NVIDIA GPUs)
- libnotify-bin (optional, for desktop notifications)

Install dependencies on Debian/Ubuntu:

```bash
sudo apt update
sudo apt install lm-sensors libnotify-bin python3-psutil python3-rich
```

## Installation

Clone the repository and run the install script:

```bash
git clone https://github.com/shi-ivam/thermals.git
cd thermals
./install.sh
```

Or manually copy thermals to your path:

```bash
cp thermals ~/.local/bin/
chmod +x ~/.local/bin/thermals
```

## Usage

Launch interactive live monitor:

```bash
thermals
```

Print a single snapshot, compact view, or plain output without ANSI colours:

```bash
thermals -1
thermals -c
thermals -1 --plain
```

Set a custom refresh interval (seconds), thresholds, or Fahrenheit display:

```bash
thermals -i 0.8
thermals --warn 72 --crit 88
thermals --fahrenheit
```

Explore hardware sensors, get tuning advice, or run a 30-second stress test:

```bash
thermals --sensors
thermals --sensors --json
thermals --advice
thermals --stress 30
thermals --stress 15 --stress-workers 4 --plain
```

Export metrics:

```bash
thermals --prometheus          # Prometheus text format
thermals --json                # Full telemetry JSON
thermals --version             # Print version
```

Alerting and logging:

```bash
thermals --alert 85            # desktop notification at >= 85°C
thermals --alert 85 --alert-cooldown 60 --on-alert "notify-send 'Laptop is hot'"
thermals --log temps.csv       # append CSV readings
```

Performance budget check:

```bash
thermals --benchmark
```

Exits non-zero if p95 collection latency exceeds 120 ms or p95 render latency exceeds 40 ms.

## Configuration

Optional file at `~/.config/thermals/config.toml` (or `$XDG_CONFIG_HOME/thermals/config.toml`):

```toml
interval = 1.5
warn = 75
crit = 85
fahrenheit = false
compact = false
alert = 85
alert_cooldown = 30
on_alert = "notify-send 'CPU hot'"
log = "~/thermals.csv"
```

CLI flags override config values.

## Keyboard Shortcuts

| Key | Description |
| --- | --- |
| q | Exit |
| Space | Pause / resume live updates |
| m | Toggle between full and compact view |
| r | Force immediate refresh |
| c | Reset peak statistics and history graphs |
| s | Start / stop CPU stress test (once all cores) |
| + / - | Increase / decrease refresh speed |

## Performance

Measured on an AMD Ryzen 5 8645HS laptop (12 threads, 2 NVMe drives, NVIDIA RTX 3050, kernel hwmon):

| Metric | Before | After |
| --- | --- | --- |
| Collector init | 101.8–110.5 ms | 18.7–19.7 ms |
| Warm `collect_all` median | 93.5–96.5 ms | 79.8–80.2 ms |
| Warm `collect_all` p95 | 111.3 ms | 89.6 ms |
| `--benchmark` p95 budget | n/a | collect 114.5 ms / 120 ms, render 0.2 ms / 40 ms (PASS) |

What changed:

- hwmon, storage-model and thermal-zone inventory is cached (5 s TTL) instead of rescanning sysfs and re-reading model/limit files every poll.
- ACPI `platform_profile` (≈102 ms per read on this firmware) is cached (10 s TTL).
- NVMe Composite is polled every sample; Sensor 1 is refreshed every fourth sample and limits are cached.
- Rich is imported lazily, so `--json`, `--prometheus`, `--plain` and `--sensors` skip the UI startup cost.
- NVIDIA sysfs detection replaces the `lspci` subprocess at startup.
- Process memory percentage uses cached total RAM and RSS instead of re-reading memory info per process.

Run `thermals --benchmark` to check the same budgets on your machine.

## License

MIT
