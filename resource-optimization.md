# Docker Resource Optimization Guide

## Current Resource Usage Analysis

### System Resources
- **Total RAM**: 61GB
- **Available**: 46GB  
- **Used**: 14GB (23%)
- **Docker containers**: ~3.5GB total
- **Desktop apps (VS Code, Brave, GNOME)**: ~4GB
- **Problem**: Runaway pytest processes consuming 97% CPU each

## Immediate Actions

### 1. Kill Runaway Background Processes
```bash
# Kill the pytest processes consuming CPU
pkill -f "pytest.*test_run.py"

# Verify they're gone
ps aux | grep pytest
```

### 2. Optimize Container Resource Limits

#### Containers Currently Too Restricted:
- **bazarr**: 44% of 512MB → increase to 1GB
- **tubesync**: 54% of 1GB → increase to 2GB
- **fileflows**: 32% of 3GB → OK but watch during transcoding

#### Containers Over-Allocated:
- **plex**: 2.7% of 8GB → reduce to 4GB (still plenty for 10-20 streams)
- **nzbget**: 0.9% of 3GB → reduce to 2GB

#### CPU Allocation Issues:
- **fileflows**: Using 14.8% CPU with cpuset="0-13" (14 cores pinned) → Good
- **plex**: cpuset="0-13" but only 0.1% usage → Consider reducing to 8 cores
- Small services (0.25 CPU): Fine for background tasks

## Resource Limit Best Practices

### Memory Guidelines:
- **Lightweight services** (prowlarr, radarr, sonarr): 1GB
- **Media processors** (bazarr, fileflows): 2-3GB  
- **Heavy services** (plex during transcoding): 4-6GB
- **Background tasks** (labelarr, profilarr): 512MB-1GB

### CPU Guidelines:
- **cpus**: Soft limit (e.g., "0.5" = 50% of 1 core)
- **cpu_shares**: Priority weighting (1024 = normal, 256 = low)
- **cpuset**: Pin to specific cores (use for GPU-bound services only)

### When to Use What:
- **cpuset**: Only for GPU services (plex, fileflows) to isolate hardware access
- **cpus + cpu_shares**: All other services for flexible CPU sharing
- **Avoid cpuset** for lightweight services - wastes cores

## Docker Daemon Resource Limits

Create `/etc/docker/daemon.json` to limit Docker's total resource consumption:

```json
{
  "default-ulimits": {
    "nofile": {
      "Name": "nofile",
      "Hard": 64000,
      "Soft": 64000
    }
  },
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  },
  "storage-driver": "overlay2",
  "default-shm-size": "256M"
}
```

After creating, restart Docker:
```bash
sudo systemctl restart docker
```

## Desktop Application Management

### VS Code Resource Optimization:
Add to your VS Code `settings.json`:
```json
{
  "files.exclude": {
    "**/.git": true,
    "**/node_modules": true,
    "**/__pycache__": true,
    "**/.pytest_cache": true
  },
  "search.exclude": {
    "**/node_modules": true,
    "**/bower_components": true,
    "**/__pycache__": true,
    "**/venv": true,
    "**/.venv": true
  },
  "files.watcherExclude": {
    "**/.git/objects/**": true,
    "**/node_modules/**": true,
    "**/__pycache__/**": true,
    "**/venv/**": true,
    "**/.venv/**": true
  },
  "terminal.integrated.gpuAcceleration": "off",
  "editor.renderWhitespace": "selection",
  "editor.minimap.enabled": false,
  "extensions.autoUpdate": false
}
```

### Browser Tab Management:
- Use "The Great Suspender" extension to suspend inactive tabs
- Keep active tabs under 20
- Use browser profiles to separate work/personal contexts

### GIMP Optimization:
Edit `~/.config/GIMP/2.10/gimprc`:
```
(tile-cache-size 2048M)  # Reduce from default 4GB
(undo-levels 10)          # Reduce from default 50
```

## Process Prioritization with nice/ionice

For background tasks (pytest, builds, etc):
```bash
# Run with lower priority (won't block interactive apps)
nice -n 19 ionice -c 3 pytest tests/

# Or retroactively lower priority of running process
renice -n 19 -p $(pgrep -f pytest)
```

For critical interactive apps:
```bash
# Run VS Code with higher priority
sudo renice -n -5 -p $(pgrep -f "code-insiders")
```

## Monitoring Commands

### Watch container resources live:
```bash
watch -n 2 'docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}" | head -25'
```

### Find CPU hogs:
```bash
ps aux --sort=-%cpu | head -15
```

### Find memory hogs:
```bash
ps aux --sort=-%mem | head -15
```

### Check swap usage (should be near 0):
```bash
free -h && swapon --show
```

### Container resource usage over time:
```bash
docker stats --no-stream | tee -a ~/container-stats-$(date +%F).log
```

## Systemd Resource Controls

For even tighter control, create systemd slices to limit Docker:

Create `/etc/systemd/system/docker.service.d/override.conf`:
```ini
[Service]
CPUQuota=80%
MemoryLimit=40G
```

Then reload:
```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
```

## Automated Cleanup

Add to crontab (`crontab -e`):
```bash
# Clean Docker every Sunday at 3am
0 3 * * 0 docker system prune -af --volumes --filter "until=168h"

# Kill long-running pytest processes (>1 hour)
*/30 * * * * for pid in $(ps -eo pid,etimes,cmd | awk '/pytest.*test_run/{if($2>3600)print $1}'); do kill $pid; done
```

## Quick Reference Card

| Scenario | Command |
|----------|---------|
| Container using too much RAM | Edit compose file, increase `mem_limit` |
| Container using too much CPU | Add/reduce `cpus: "0.5"` |
| Find what's using resources | `docker stats --no-stream` |
| Kill runaway process | `pkill -f "process_name"` |
| Lower process priority | `renice -n 19 -p PID` |
| Clean Docker cache | `docker system prune -af` |
| Check available RAM | `free -h` |
| Monitor live resource usage | `htop` or `btop` |

## Recommended Changes to Apply Now

See the docker-compose file edits below that will be applied automatically.
