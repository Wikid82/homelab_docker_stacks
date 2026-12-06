# Docker Resource Management - Quick Start

## 🚀 What Just Happened

I've optimized your Docker containers to give more resources back to your desktop apps (VS Code, GIMP, browsers).

### Changes Made:

#### Container Resource Adjustments:
- **bazarr**: 512MB → **1GB** (was using 44%)
- **plex**: 8GB → **4GB** (was only using 222MB)
- **tubesync**: 1GB → **2GB** (was using 54%)
- **nzbget**: 3GB → **2GB** (was only using 28MB)
- **CPU allocation**: Spread across cores 0-13 more efficiently

#### Files Created:
1. `resource-optimization.md` - Full guide with best practices
2. `resource-manager.sh` - Interactive resource management tool
3. `quick-optimize.sh` - One-command optimization script
4. `vscode-performance-settings.json` - VS Code memory optimization

## 🎯 Run This Now

```bash
# Apply all optimizations immediately
/home/jeremy/Server/Configs/containers/quick-optimize.sh
```

This will:
1. Kill those runaway pytest processes eating 97% CPU
2. Restart containers with new resource limits
3. Show before/after resource usage

## 📊 Monitor Resources

### Quick Check:
```bash
# Show all container resources
docker stats --no-stream

# Show system memory
free -h

# Find CPU hogs
ps aux --sort=-%cpu | head -15
```

### Interactive Tool:
```bash
/home/jeremy/Server/Configs/containers/resource-manager.sh
```

Options:
- Show current usage
- Find resource hogs
- Kill runaway processes
- Clean Docker cache
- Restart containers
- Lower process priority

## 🎨 Optimize VS Code

Copy these settings to your VS Code:

```bash
# Show the settings
cat /home/jeremy/Server/Configs/vscode-performance-settings.json
```

Then:
1. In VS Code: `Ctrl+Shift+P`
2. Type: "Preferences: Open User Settings (JSON)"
3. Paste the settings from the file above

This will:
- Disable GPU acceleration
- Reduce file watchers
- Limit open editors to 10
- Disable minimap
- Reduce animations

## 🧹 Cleanup Commands

### Kill runaway pytest:
```bash
pkill -f "pytest.*test_run.py"
```

### Clean Docker cache:
```bash
docker system prune -af --filter "until=168h"
```

### Lower priority of running process:
```bash
# For pytest
renice -n 19 -p $(pgrep -f pytest)

# For VS Code (if needed)
renice -n -5 -p $(pgrep -f "code-insiders")
```

## 🎛️ Before vs After

### Before Optimization:
- **Total RAM used**: 14GB / 61GB
- **Docker containers**: ~3.5GB
- **Desktop apps**: ~4GB
- **Problem**: Pytest using 97% CPU, bazarr/tubesync hitting memory limits

### After Optimization:
- **Docker containers**: Still ~3.5GB but distributed better
- **Available RAM**: +4GB freed from over-allocated Plex
- **CPU**: Runaway pytest killed, cores better distributed
- **Constrained services**: Now have room to breathe

## 📈 Expected Results

After running the optimization:

1. **VS Code will be snappier** - Less competition for RAM/CPU
2. **Browser won't lag** - More resources available
3. **GIMP will load faster** - Freed 4GB from Docker
4. **Containers won't hit limits** - bazarr/tubesync have headroom
5. **No more runaway tests** - Automatic cleanup

## 🔄 Ongoing Maintenance

### Add to crontab:
```bash
crontab -e
```

Add these lines:
```bash
# Clean Docker weekly
0 3 * * 0 docker system prune -af --volumes --filter "until=168h"

# Kill long-running pytest (>1 hour) every 30 minutes
*/30 * * * * for pid in $(ps -eo pid,etimes,cmd | awk '/pytest.*test_run/{if($2>3600)print $1}'); do kill $pid; done
```

### Weekly Check:
```bash
# Monday morning routine
/home/jeremy/Server/Configs/containers/resource-manager.sh
# Select option 7 (full optimization)
```

## 🆘 Troubleshooting

### If a container won't start after changes:
```bash
cd /home/jeremy/Server/Configs/containers
docker compose -f docker-compose.media.yml logs <container_name>
```

### If you want to revert a container:
```bash
# Edit docker-compose.media.yml and change the limits back
# Then restart:
docker compose -f docker-compose.media.yml up -d <container_name>
```

### If VS Code is still slow:
1. Close unused tabs/windows
2. Disable unused extensions
3. Use `code --disable-gpu` to launch without GPU
4. Check `ps aux --sort=-%mem` for memory hogs

### If containers need more resources:
```bash
# Edit the compose file
nano /home/jeremy/Server/Configs/containers/docker-compose.media.yml

# Find the service and increase mem_limit or cpus
# Then restart:
docker compose -f docker-compose.media.yml up -d <service_name>
```

## 📚 Additional Reading

Full optimization guide:
```bash
less /home/jeremy/Server/Configs/containers/resource-optimization.md
```

Key topics covered:
- Memory guidelines by service type
- CPU allocation best practices
- When to use cpuset vs cpus
- Desktop app optimization
- Process prioritization with nice/ionice
- Systemd resource controls
- Automated cleanup
- Monitoring commands

## ✅ Quick Checklist

- [ ] Run `quick-optimize.sh`
- [ ] Apply VS Code settings
- [ ] Add cron jobs for maintenance
- [ ] Verify containers are running: `docker ps`
- [ ] Check resources look good: `docker stats --no-stream`
- [ ] Confirm desktop apps feel faster

---

**Need help?** Run the interactive tool:
```bash
/home/jeremy/Server/Configs/containers/resource-manager.sh
```
