# Hermes Gateway on Termux

Autostart [Hermes Agent](https://github.com/NousResearch/hermes-agent) gateway on Android via Termux. Uses `termux-services` (runit) for process supervision — gateway survives reboots, crashes, and Android OS updates.

## What you get

- Gateway starts automatically when you open Termux
- Crashes are auto-restarted by runit
- Logs go to `~/.hermes/logs/gateway.log`
- One command to start, stop, or check status

## Requirements

- [Termux](https://f-droid.org/packages/com.termux/) (F-Droid version recommended)
- [Termux:API](https://f-droid.org/packages/com.termux.api/) add-on
- [Hermes Agent](https://github.com/NousResearch/hermes-agent) installed (`hermes` command available)
- `termux-services` package

## Install

### 1. Install packages

```bash
pkg install termux-services
```

### 2. Install the service

```bash
# Clone this repo
git clone https://github.com/genie-wheely/hermes-gateway-termux.git

# Copy service files
mkdir -p $PREFIX/var/service/hermes-gateway/log
cp hermes-gateway-termux/service/run $PREFIX/var/service/hermes-gateway/run
cp hermes-gateway-termux/service/log/run $PREFIX/var/service/hermes-gateway/log/run
chmod +x $PREFIX/var/service/hermes-gateway/run
chmod +x $PREFIX/var/service/hermes-gateway/log/run

# Create log directory
mkdir -p ~/.hermes/logs
```

### 3. Start the gateway

```bash
# Using the wrapper script
./hermes-gateway-termux/gateway.sh start

# Or directly with runit
sv up hermes-gateway
```

### 4. Verify

```bash
./hermes-gateway-termux/gateway.sh status
```

Expected output:
```
run: hermes-gateway: (pid 9317) 127s
---
Gateway running with platforms: whatsapp, ...
```

## Autostart on Termux open

Add this to your `~/.bashrc`:

```bash
# Start runit service supervisor on Termux open
if ! pgrep -f "runsvdir.*$PREFIX/var/service" > /dev/null 2>&1; then
    runsvdir "$PREFIX/var/service" &
fi

# Make sv available without exporting SVDIR each time
export SVDIR="$PREFIX/var/service"
```

## Usage

```bash
./gateway.sh status    # Check if gateway is running
./gateway.sh start     # Start the gateway
./gateway.sh stop      # Stop the gateway
./gateway.sh restart   # Restart the gateway
./gateway.sh log       # Tail the gateway log
```

## How it works

```
Termux opens
  └─ ~/.bashrc → runsvdir $PREFIX/var/service
       ├─ runsv hermes-gateway → hermes gateway run
       │    └─ WhatsApp bridge (node)
       │    └─ Telegram bot
       │    └─ ...other platforms
       └─ runsv sshd
       └─ runsv ssh-agent
```

`runsv` monitors the process. If it crashes, it restarts it. If the Android OS kills Termux in the background, the gateway restarts when you reopen Termux.

## Files

```
hermes-gateway-termux/
├── gateway.sh              # Wrapper script (start/stop/status/log)
├── service/
│   ├── run                 # runit service — starts hermes gateway
│   └── log/
│       └── run             # runit logger — writes to ~/.hermes/logs/
└── README.md               # This file
```

## Troubleshooting

**Gateway won't start:**
```bash
# Check runsvdir is running
ps aux | grep runsvdir

# Start it manually
runsvdir "$PREFIX/var/service" &

# Check service status
sv status hermes-gateway

# View svlogd output
cat ~/.hermes/logs/current
```

**"Service installation is not supported":**
`hermes gateway install` doesn't work on Termux — that's for systemd/launchd. This runit setup replaces it.

**Gateway dies when Termux closes:**
Android kills background processes aggressively. Make sure `termux-services` and `runsvdir` are in your `~/.bashrc` so they restart when you open Termux. For 24/7 uptime, disable battery optimization for Termux in Android settings.
