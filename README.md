# thermals

A terminal dashboard that shows what your Linux laptop's hardware is doing right now: CPU and GPU temperatures, drive temperatures, fan speed, battery health and the processes using your CPU. It also includes a stress test, a tuning advisor, a sensor explorer and Prometheus export.

Everything is read-only. `thermals` only reads sensors and never changes system settings — the tuning advisor prints the commands you can run yourself.

## Quick start

Clone, install and run:

```bash
git clone https://github.com/shi-ivam/thermals.git
cd thermals
./install.sh
thermals
```

That is it. You should see a live dashboard that refreshes every 1.5 seconds. Press `q` to exit.

Not ready to install? Run it directly from the clone:

```bash
./thermals
```

## What you will see

A single snapshot (`thermals -1 --plain`) looks like this:

```text
======================================================================
THERMALS MONITOR - LENOVO LOQ 15AHP9 - 2026-12-22 13:05:00
Status: HOT | Max Temp: 82.1°C | Uptime: 1h 58m
======================================================================
[CPU] AMD Ryzen 5 8645HS w/ Radeon 760M Graphics
  Package Temp : 82.1°C
  Total Usage  : 35.4%
  Average Clock: 4182 MHz  (Gov: powersave, Throttling: False)
  History      : Temp                        ▁  Load              ▁
[GPU Discrete] NVIDIA GeForce RTX 3050 6GB Laptop GPU
  Temp: 54.0°C | Load: 0% | VRAM: 1/6144MB | Power: 9.4W
[GPU Integrated] AMD Radeon Graphics (iGPU)
  Temp: 51.0°C | Power: 34.8W | Clock: 800MHz
[Storage NVMe]
  WD_BLACK SN770 1TB: Composite: 53.9°C, Sensor 1: 74.8°C
[Fans] acpi_fan(fan1): 3700 RPM
[Thermal Zones] acpitz: 81.0°C
[Power] Battery: 99% (Not charging, 0.0W) | AC Online | Cycles: 650 | Health: 92.3%
[Top CPU Processes]
  PID 173583  python               118.0% CPU    0.2% MEM
  PID 4399    firefox                9.9% CPU    1.8% MEM
======================================================================
```

**Status levels** (based on the hottest sensor): `NORMAL` below warn − 15°C, `WARM` from warn − 15°C, `HOT` from warn (default 75°C), `CRITICAL` at crit (default 85°C). Change the thresholds with `--warn` and `--crit`.

Sections for hardware you do not have (for example NVIDIA GPU or NVMe drives) simply do not appear.

## Common tasks

| I want to... | Command |
| --- | --- |
| Watch everything live | `thermals` |
| Print one snapshot and exit | `thermals -1` |
| Use less screen space | `thermals -c` |
| Refresh faster or slower | `thermals -i 0.8` or `thermals -i 3` |
| Show temperatures in Fahrenheit | `thermals --fahrenheit` |
| Change warning/critical thresholds | `thermals --warn 72 --crit 88` |
| See every sensor on the machine | `thermals --sensors` |
| Get power/thermal tuning tips | `thermals --advice` |
| Test cooling under full CPU load | `thermals --stress 30` |
| Get JSON for a script | `thermals --json` |
| Get Prometheus metrics | `thermals --prometheus` |
| Log readings to a CSV file | `thermals --log temps.csv` |
| Get a desktop alert when it gets hot | `thermals --alert 85` |
| Check performance budgets | `thermals --benchmark` |
| Print version | `thermals --version` |

### See every sensor

`thermals --sensors` lists every hwmon chip and channel (temperatures with limits, fans, PWM, voltages, power, current), thermal zones and cooling devices in one view. Add `--json` for machine-readable output.

### Get tuning advice

`thermals --advice` prints ranked, read-only recommendations with the exact commands to run. Nothing is applied automatically.

```text
1. [MEDIUM] Disable CPU boost / turbo
   Cuts peak package power and temperature at the cost of top-end single-core speed.
   Run: echo 0 | sudo tee /sys/devices/system/cpu/cpufreq/boost
```

### Stress test your cooling

`thermals --stress 30` puts all cores under full load for 30 seconds and reports temperatures, clock speed, load, throttling events and a summary. Use `--stress-workers 4` to limit worker processes or `--plain` for plain text.

### Export metrics

`thermals --prometheus` prints Prometheus text-exposition format, ready for `node_exporter`'s textfile collector or any scraper. `thermals --json` dumps the full telemetry as JSON.

### Alerts and logging

```bash
thermals --alert 85                                            # desktop notification at >= 85°C
thermals --alert 85 --alert-cooldown 60 --on-alert "notify-send 'Laptop is hot'"
thermals --log temps.csv                                       # append CSV readings
```

The `--on-alert` command receives `THERMALS_TEMP` and `THERMALS_STATUS` in its environment.

## Interactive dashboard controls

| Key | Action |
| --- | --- |
| q | Exit |
| Space | Pause / resume live updates |
| m | Toggle between full and compact view |
| r | Force immediate refresh |
| c | Reset peak statistics and history graphs |
| s | Start / stop CPU stress test (once all cores) |
| + / - | Increase / decrease refresh speed |

## Configuration file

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

Command-line flags override config values.

## Requirements

- Linux kernel 5.x+
- Python 3.8+
- Python packages: `psutil`, `rich`
- Optional: `lm-sensors` (extra sensors), `nvidia-smi` (NVIDIA GPU details), `libnotify-bin` (desktop notifications)

Install dependencies on Debian/Ubuntu:

```bash
sudo apt update
sudo apt install lm-sensors libnotify-bin python3-psutil python3-rich
```

On Fedora:

```bash
sudo dnf install lm_sensors libnotify python3-psutil python3-rich
```

### Manual installation

```bash
cp thermals ~/.local/bin/
chmod +x ~/.local/bin/thermals
```

Make sure `~/.local/bin` is on your `PATH`.

## Features

- **CPU monitoring**: package temperature, per-core utilization, clock speeds, scaling governor, and thermal throttling status (cooling state plus kernel throttle counters).
- **GPU monitoring**: dedicated NVIDIA GPU (multi-GPU aware; temperature, power draw, core load, VRAM, fan, thermal slowdown, D3cold sleep detection) and integrated AMD/Intel graphics (edge/junction sensors, power, clock).
- **Storage monitoring**: NVMe/SATA drive temperatures (Composite + Sensor 1), cached thermal limits, and critical thresholds.
- **Cooling and power**: fan RPM, PWM duty and control mode, ACPI thermal zones with trip points, kernel cooling devices, battery percentage, charging status, wattage, cycle count, battery health (% of design capacity), charge limit and AC adapter state.
- **Process tracking**: top CPU-consuming processes with CPU and memory usage.
- **Thermal history sparklines**: rolling 120-sample trends for CPU/GPU temperature and load, shown in the dashboard and plain output.
- **CPU stress test**: zero-dependency all-core stress mode (`--stress`) with live temperatures, clock, load, throttle events and a summary report.
- **Tuning advisor**: read-only, ranked power/thermal recommendations with exact commands (governor, turbo/boost, energy-performance preference, platform profile, charge limit, fan PWM mode) — inspired by auto-cpufreq.
- **Full sensor explorer** (`--sensors`): every hwmon chip and channel, thermal zone and cooling device in one tool.
- **Prometheus export** (`--prometheus`): metrics for node_exporter's textfile collector or any scraper.
- **Configurable thresholds and units**: `--warn` / `--crit`, Celsius/Fahrenheit, optional config file.
- **Alerting and logging**: notify-send alerts with cooldown, terminal bell, custom `--on-alert` hook, CSV logging, JSON output.
- **Performance benchmark**: `--benchmark` checks per-poll collection and render latency budgets.
- **Modes**: interactive live dashboard, compact view, single snapshot, plain output, JSON, Prometheus, CSV.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `thermals: command not found` | Run `./install.sh` and add `~/.local/bin` to your `PATH`, or run `./thermals` from the repo folder. |
| Missing sensors or temperatures | Install `lm-sensors` and run `sudo sensors-detect`. Some laptops hide sensors from the kernel; those values will not appear. |
| No NVIDIA GPU details | Make sure `nvidia-smi` works in a terminal and the NVIDIA driver is loaded. |
| No desktop notifications | Install `libnotify-bin` (Debian/Ubuntu) or `libnotify` (Fedora). |
| `ModuleNotFoundError: psutil` or `rich` | Install `python3-psutil` and `python3-rich` with your package manager. |
| Some panels show "N/A" | That sensor is not exposed on your hardware. The rest of the tool still works. |

## Performance

Measured on an AMD Ryzen 5 8645HS laptop (12 threads, 2 NVMe drives, NVIDIA RTX 3050, kernel hwmon):

| Metric | Before | After |
| --- | --- | --- |
| Collector init | 101.8–110.5 ms | 18.7–19.7 ms |
| Warm `collect_all` median | 93.5–96.5 ms | 79.8–80.2 ms |
| Warm `collect_all` p95 | 111.3 ms | 89.6 ms |
| `--benchmark` p95 budget | n/a | collect 114.5 ms / 120 ms, render 0.2 ms / 40 ms (PASS) |

What changed:

- hwmon, storage-model and thermal-zone inventory is cached (5 s TTL) instead of rescanning sysfs every poll.
- ACPI `platform_profile` (about 102 ms per read on this firmware) is cached (10 s TTL).
- NVMe Composite is polled every sample; Sensor 1 is refreshed every fourth sample and limits are cached.
- Rich is imported lazily, so `--json`, `--prometheus`, `--plain` and `--sensors` skip the UI startup cost.
- NVIDIA sysfs detection replaces the `lspci` subprocess at startup.
- Process memory percentage uses cached total RAM and RSS instead of re-reading memory info per process.

Exits non-zero if p95 collection latency exceeds 120 ms or p95 render latency exceeds 40 ms. Run `thermals --benchmark` to check the same budgets on your machine.

## License

MIT
