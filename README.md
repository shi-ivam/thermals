# thermals

Terminal hardware telemetry and thermal monitor for Linux laptops.

## Features

- Real-time CPU monitoring: package temperature, per-core utilization, clock speeds, scaling governor, and thermal throttling status.
- GPU monitoring: dedicated NVIDIA GPU (temperature, power draw, core load, VRAM, and D3cold sleep detection) and integrated AMD/Intel graphics.
- Storage monitoring: NVMe drive temperatures, individual sensor readings, and critical thermal limits.
- Cooling and power: fan speeds in RPM, battery percentage, charging status, wattage, cycle count, and AC adapter state.
- Process tracking: top CPU-consuming processes in real time.
- Flexible modes: interactive live dashboard, compact view, single snapshot, JSON output, and CSV logging.
- Desktop alerting: notifications via notify-send when temperatures exceed a specified threshold.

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

Print a single snapshot and exit:

```bash
thermals -1
```

Run in compact mode:

```bash
thermals -c
```

Set a custom refresh interval (in seconds):

```bash
thermals -i 0.8
```

Send a desktop notification if temperature reaches or exceeds 85°C:

```bash
thermals --alert 85
```

Log continuous readings to a CSV file:

```bash
thermals --log temps.csv
```

Dump telemetry in JSON format:

```bash
thermals --json
```

## Keyboard Shortcuts

| Key | Description |
| --- | --- |
| q | Exit |
| Space | Pause / resume live updates |
| m | Toggle between full and compact view |
| r | Force immediate refresh |
| c | Reset peak statistics |
| + / - | Increase / decrease refresh speed |

## License

MIT
