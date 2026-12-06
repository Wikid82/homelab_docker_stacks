# Application Optimization Guide

## VS Code Insiders

### Settings to Add (Ctrl+Shift+P → "Preferences: Open User Settings (JSON)")

```json
{
  "search.followSymlinks": false,
  "files.watcherExclude": {
    "**/__pycache__/**": true,
    "**/venv/**": true,
    "**/node_modules/**": true
  },
  "editor.minimap.enabled": false,
  "git.autorefresh": false,
  "python.analysis.indexing": false,
  "github.copilot.editor.enableAutoCompletions": false,
  "terminal.integrated.gpuAcceleration": "off"
}
```

### Extensions to Disable (When Not Needed)

- Google Gemini Code Assist (20% CPU usage when active)
- GitHub Copilot (use only when needed)
- Docker/Containers (unless actively working with containers)

---

## Brave Browser

### Launch with Optimizations

Use: `~/bin/brave-optimized.sh` instead of regular brave

- Limits renderer processes to 4
- Disables crash reporting
- Enables GPU acceleration optimizations

### Browser Settings

1. **Settings → System**
   - ✓ Use hardware acceleration when available
   - ✗ Continue running apps in background when closed

2. **Settings → Performance**
   - ✓ Memory Saver (saves ~1GB per 10 tabs)
   - Shutdown level: Moderate

3. **Close unused tabs** - Each tab = ~100-200MB RAM

---

## GIMP

### Settings (Edit → Preferences)

1. **Environment → Resource Consumption**
   - Tile cache size: 8192 MB
   - Number of threads: 8
   - Undo levels: 10

2. **System Resources**
   - Maximum new image size: 512 MB
   - ✓ Use OpenCL

3. **When Working**
   - Close unused images
   - Flatten layers when done editing
   - Use "Export" instead of "Save As" to avoid XCF overhead

---

## System-Wide Optimizations

### Current Container Allocations

- Total: ~15 CPUs across all services
- Fileflows: cores 8-15 (transcoding)
- NZBGet: cores 4-7 (downloads)
- Plex: All cores (host networking)

### Best Practices

1. **Don't run heavy tasks simultaneously:**
   - GIMP editing + Video transcoding = CPU overload
   - Kometa runs + VS Code AI = Memory pressure

2. **Monitor with:**

   ```bash
   htop  # or
   btop  # better alternative
   ```

3. **Check container stats:**

   ```bash
   docker stats
   ```
