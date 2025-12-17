# Quick Start Guide - UPS Status Widget

Get your UPS monitoring widget up and running in minutes!

## Prerequisites

You need:
- KDE Plasma 6
- CyberPower UPS connected via USB
- PowerPanel software installed

## 5-Minute Setup

### Step 1: Install PowerPanel (if not already installed)

```bash
# Arch Linux
yay -S powerpanel

# Ubuntu/Debian - download from CyberPower website
# https://www.cyberpowersystems.com/products/software/power-panel-personal/
```

### Step 2: Test Your Setup

```bash
cd plasma-ups-status
./test-setup.sh
```

This will check:
- ✓ pwrstat is installed
- ✓ UPS is detected
- ✓ Sudo configuration (probably ✗ not yet configured)
- ✓ Plasma 6 is available

### Step 3: Configure Sudo (REQUIRED)

This widget needs to run `pwrstat` without a password prompt.

```bash
sudo visudo
```

Add this line at the end (replace `USERNAME` with your username):
```
USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

**Example:**
```
colby ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

Save and exit (Ctrl+X, Y, Enter).

**Verify it works:**
```bash
sudo /usr/sbin/pwrstat -status
```

Should run without asking for a password and show your UPS info.

### Step 4: Install the Widget

```bash
./install.sh
```

### Step 5: Add to Panel

1. Right-click your panel → "Add Widgets..."
2. Search for "UPS Status"
3. Drag to your panel
4. Done! 🎉

## Customization

Right-click the widget → "Configure UPS Status..." to:
- Change the icon (🔋, ⚡, 🔌, 🪫, 🔆)
- Pick which metric to display
- Set refresh interval

**Pro tip:** Click any field in the popup to instantly display it in your panel!

## Troubleshooting

### Widget shows "Error"

1. Test pwrstat manually:
   ```bash
   sudo /usr/sbin/pwrstat -status
   ```

2. If it asks for password, sudo isn't configured correctly (see Step 3)

3. If command not found, pwrstat isn't installed (see Step 1)

### Widget not in widget list

Restart Plasma:
```bash
kquitapp6 plasmashell && kstart6 plasmashell
```

## Need More Help?

See the full [README.md](README.md) for:
- Detailed troubleshooting
- Alternative installation methods
- Technical details
- Uninstallation instructions

## Common Issues

| Problem | Solution |
|---------|----------|
| "Error" displayed | Check sudo configuration (Step 3) |
| "Loading..." never changes | Run `./test-setup.sh` to diagnose |
| pwrstat asks for password | Re-do Step 3, verify with `sudo -l` |
| Widget crashes Plasma | Check logs: `journalctl -xe \| grep plasma` |
| Wrong UPS data | UPS may not be supported, check with `pwrstat -status` |

## Quick Uninstall

```bash
./uninstall.sh
```

That's it! Enjoy monitoring your UPS! 🔋
