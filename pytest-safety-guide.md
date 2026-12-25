# Pytest Process Safety Guide

## Problem
Pytest processes running indefinitely, consuming CPU for hours and blocking desktop applications.

## Solutions

### Option 1: Use the Timeout Script (Recommended)

Your project already has `scripts/pytest-timeout.sh` which automatically kills tests after 30 minutes:

```bash
cd /home/jeremy/Server/Projects/researcharr

# Default 30-minute timeout
./scripts/pytest-timeout.sh tests/run/test_run.py --maxfail=1 --disable-warnings

# Custom timeout (e.g., 1 hour)
PYTEST_TIMEOUT=3600 ./scripts/pytest-timeout.sh tests/run/test_run.py
```

### Option 2: Add pytest-timeout Plugin

Install the pytest-timeout plugin to automatically kill hung tests:

```bash
cd /home/jeremy/Server/Projects/researcharr
source .venv/bin/activate
pip install pytest-timeout
```

Then add to `pyproject.toml`:

```toml
[tool.pytest.ini_options]
timeout = 300  # 5 minutes per test
timeout_method = "thread"  # or "signal"
```

Or run with CLI:
```bash
pytest tests/run/test_run.py --timeout=300
```

### Option 3: Use timeout Command

Wrap any pytest command with `timeout`:

```bash
# Kill after 30 minutes
timeout 30m pytest tests/run/test_run.py --maxfail=1 --disable-warnings

# Kill after 1 hour
timeout 1h pytest tests/run/test_run.py
```

### Option 4: Systemd User Timer (Background Safety Net)

Create a systemd user service that automatically kills long-running pytest:

**~/.config/systemd/user/pytest-killer.service**
```ini
[Unit]
Description=Kill long-running pytest processes

[Service]
Type=oneshot
ExecStart=/bin/bash -c 'for pid in $(ps -eo pid,etimes,cmd | awk "/pytest.*test_run/{if(\$2>3600)print \$1}"); do kill -9 $pid 2>/dev/null && echo "Killed pytest PID $pid"; done'
```

**~/.config/systemd/user/pytest-killer.timer**
```ini
[Unit]
Description=Kill pytest processes running longer than 1 hour

[Timer]
OnCalendar=*:0/30  # Every 30 minutes
Persistent=true

[Install]
WantedBy=timers.target
```

Enable it:
```bash
mkdir -p ~/.config/systemd/user
# Create the files above, then:
systemctl --user daemon-reload
systemctl --user enable --now pytest-killer.timer
systemctl --user status pytest-killer.timer
```

### Option 5: Cron Job (Simplest Background Safety Net)

Add to crontab (`crontab -e`):

```bash
# Kill pytest processes running longer than 1 hour, every 30 minutes
*/30 * * * * for pid in $(ps -eo pid,etimes,cmd | awk '/pytest.*test_run/{if($2>3600)print $1}'); do kill -9 $pid 2>/dev/null; done
```

### Option 6: Shell Wrapper with Automatic Cleanup

Create a wrapper script for your pytest commands:

**~/bin/safe-pytest.sh**
```bash
#!/bin/bash
# Safe pytest wrapper with automatic timeout and cleanup

TIMEOUT="${PYTEST_TIMEOUT:-1800}"  # 30 minutes default
CLEANUP_TRAP=true

# Cleanup function
cleanup() {
    if [[ -n "${PYTEST_PID:-}" ]]; then
        echo "Cleaning up pytest process ${PYTEST_PID}..."
        kill -9 ${PYTEST_PID} 2>/dev/null || true
        
        # Kill any child processes
        pkill -9 -P ${PYTEST_PID} 2>/dev/null || true
    fi
}

# Set trap to cleanup on exit, interrupt, or timeout
trap cleanup EXIT INT TERM

# Run pytest in background
cd /home/jeremy/Server/Projects/researcharr
.venv/bin/python -m pytest "$@" &
PYTEST_PID=$!

# Wait with timeout
timeout ${TIMEOUT} wait ${PYTEST_PID} || {
    echo "Pytest timed out after ${TIMEOUT} seconds!"
    cleanup
    exit 124
}
```

Make executable and use:
```bash
chmod +x ~/bin/safe-pytest.sh
~/bin/safe-pytest.sh tests/run/test_run.py --maxfail=1
```

## Recommended Approach

**Immediate**: Use Option 1 (your existing timeout script)
```bash
./scripts/pytest-timeout.sh tests/run/test_run.py
```

**Long-term**: Add Option 5 (cron job) as a safety net:
```bash
crontab -e
# Add:
*/30 * * * * for pid in $(ps -eo pid,etimes,cmd | awk '/pytest.*test_run/{if($2>3600)print $1}'); do kill -9 $pid 2>/dev/null; done
```

This combination ensures:
1. Tests timeout after 30 minutes by default
2. Any runaway tests are killed automatically every 30 minutes
3. Manual kill is still available via `resource-manager.sh`

## Quick Commands

```bash
# Check for running pytest
ps aux | grep pytest | grep -v grep

# Kill all pytest processes
pkill -9 -f pytest

# Kill pytest older than 1 hour
for pid in $(ps -eo pid,etimes,cmd | awk '/pytest/{if($2>3600)print $1}'); do kill -9 $pid; done

# Run with timeout
timeout 30m pytest tests/
```

## VS Code Integration

Add to your VS Code tasks for researcharr project:

```json
{
    "label": "Pytest: Run with Timeout",
    "type": "shell",
    "command": "./scripts/pytest-timeout.sh",
    "args": ["tests/run/test_run.py", "--maxfail=1"],
    "options": {
        "cwd": "${workspaceFolder}"
    },
    "problemMatcher": "$pytest"
}
```
