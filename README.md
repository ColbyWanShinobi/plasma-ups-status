# UPS Status - Plasma 6 Widget

A KDE Plasma 6 widget that displays real-time UPS (Uninterruptible Power Supply) status information in your panel. Monitors CyberPower UPS devices using the `pwrstat` utility.

## Features

- **Real-time monitoring** of UPS status with configurable refresh intervals (5-300 seconds)
- **Customizable panel display** - choose which metric to show (battery capacity, load, runtime, etc.)
- **Emoji icon support** - select from 🔋, ⚡, 🔌, 🪫, or 🔆
- **Detailed popup view** - click to see all UPS metrics
- **Quick field selection** - click any field in the popup to display it in the panel
- **Visual feedback** - error states highlighted in red
- **Lightweight and efficient** - minimal resource usage

## Screenshots

**Panel Widget:**
```
🔋 95%
```

**Popup View:**
Shows all available UPS data including:
- Model Name and Firmware
- State (Normal, On Battery, etc.)
- Battery Capacity
- Remaining Runtime
- Load (Watts and Percentage)
- Line Interaction
- Utility/Output Voltage
- Last Power Event

## Requirements

### System Requirements
- KDE Plasma 6
- Qt 6
- CyberPower PowerPanel (pwrstat utility)

### Software Dependencies
```bash
# Install pwrstat from CyberPower
# Download from: https://www.cyberpowersystems.com/products/software/power-panel-personal/

# Arch Linux (AUR)
yay -S powerpanel

# Ubuntu/Debian
# Download .deb from CyberPower website and install:
sudo dpkg -i powerpanel_*.deb
```

### Sudo Configuration
This widget requires passwordless sudo access to run `pwrstat`. See the **Configuring Sudoers** section below for detailed instructions.

## Installation

### Method 1: Using the Install Script (Recommended)

```bash
cd plasma-ups-status
./install.sh
```

The script will:
- Check for required dependencies
- Install or upgrade the widget
- Provide next steps for configuration

### Method 2: Manual Installation with kpackagetool6

```bash
# Install
kpackagetool6 --install plasma-ups-status

# Or upgrade if already installed
kpackagetool6 --upgrade plasma-ups-status
```

### Method 3: Manual Installation (Copy Method)

```bash
# Copy widget to local plasmoids directory
mkdir -p ~/.local/share/plasma/plasmoids/
cp -r plasma-ups-status ~/.local/share/plasma/plasmoids/com.owljet.ups-status

# Restart Plasma Shell
kquitapp6 plasmashell && kstart6 plasmashell
```

### Adding the Widget to Your Panel

1. Right-click on your Plasma panel
2. Select **"Add Widgets..."**
3. Search for **"UPS Status"**
4. Drag the widget to your desired position on the panel

Alternatively, you can add it from the widget explorer:
- Click the "Add Widgets" button on your panel
- Find "UPS Status" under "System Information"
- Click to add

## Configuring Sudoers

The widget needs to run `sudo /usr/sbin/pwrstat -status` without a password prompt. Here are multiple methods to configure this:

### Method 1: Using visudo (Recommended)

This is the safest method as it validates your sudoers file syntax.

```bash
sudo visudo
```

Add the following line at the end of the file (replace `USERNAME` with your actual username):

```
USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

**Example:**
```
colby ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

Save and exit (Ctrl+X, then Y, then Enter if using nano).

### Method 2: Creating a Sudoers Drop-in File

This method keeps your changes separate from the main sudoers file.

```bash
# Create a new sudoers file for pwrstat
sudo visudo -f /etc/sudoers.d/pwrstat
```

Add this line (replace `USERNAME` with your username):
```
USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

Save and exit. Then set correct permissions:
```bash
sudo chmod 0440 /etc/sudoers.d/pwrstat
```

### Method 3: Using a User Group

If you want to allow multiple users to run the widget:

```bash
# Create a group for UPS monitoring
sudo groupadd upsmonitor

# Add your user to the group
sudo usermod -aG upsmonitor $USER

# Create sudoers rule for the group
sudo visudo -f /etc/sudoers.d/pwrstat
```

Add this line:
```
%upsmonitor ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat
```

**Log out and log back in** for group membership to take effect.

### Verifying Sudo Configuration

Test that sudo is configured correctly:

```bash
sudo /usr/sbin/pwrstat -status
```

If configured correctly, this should:
- Run without asking for a password
- Display your UPS status information

If it asks for a password, check:
1. Your username is spelled correctly in the sudoers file
2. The path `/usr/sbin/pwrstat` is correct (use `which pwrstat` to verify)
3. You've saved the sudoers file properly
4. If using groups, you've logged out and back in

## Configuration

### Accessing Settings

Right-click the widget in your panel and select **"Configure UPS Status..."**

### Available Settings

#### Panel Icon
Choose from:
- 🔋 Battery (default)
- ⚡ Lightning
- 🔌 Plug
- 🪫 Low Battery
- 🔆 Brightness

#### Display Field
Select which UPS metric to show in the panel:
- State
- Battery Capacity (default)
- Remaining Runtime
- Load
- Load (Watt)
- Line Interaction
- Test Result
- Last Power Event

**Tip:** You can also click any field in the popup to instantly set it as the display field!

#### Refresh Interval
Configure how often the widget updates (5-300 seconds, default: 30)

Lower values provide more real-time information but use slightly more CPU.

## Usage

### Panel Display
The widget shows your selected metric in the panel with an icon:
```
🔋 95%        # Battery capacity
⚡ 150 W      # Load in watts
🔌 Normal     # UPS state
```

### Popup View
Click the widget to open a detailed view showing:
- All available UPS metrics
- Click any metric to set it as the panel display
- Refresh button for manual updates
- Current refresh interval information

### Color Indicators
- **Normal text**: UPS is functioning normally
- **Red text**: Error reading UPS status (check pwrstat and sudo configuration)

## Uninstallation

### Method 1: Using the Uninstall Script

```bash
cd plasma-ups-status
./uninstall.sh
```

### Method 2: Using kpackagetool6

```bash
kpackagetool6 --remove com.owljet.ups-status
```

### Method 3: Manual Removal

```bash
rm -rf ~/.local/share/plasma/plasmoids/com.owljet.ups-status
kquitapp6 plasmashell && kstart6 plasmashell
```

### Removing Sudoers Configuration

After uninstalling the widget, you may want to remove the sudo configuration:

```bash
# If you edited /etc/sudoers directly
sudo visudo
# Remove the line: USERNAME ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat

# If you created a drop-in file
sudo rm /etc/sudoers.d/pwrstat
```

## Troubleshooting

### Widget Shows "Error" or "Loading..."

**Possible causes and solutions:**

1. **pwrstat not installed**
   ```bash
   # Check if pwrstat is installed
   which pwrstat

   # If not found, install PowerPanel
   ```

2. **Sudo not configured correctly**
   ```bash
   # Test sudo access
   sudo /usr/sbin/pwrstat -status

   # Should run without password prompt
   # If it asks for password, review the "Configuring Sudoers" section
   ```

3. **Wrong pwrstat path**
   ```bash
   # Find pwrstat location
   which pwrstat

   # If it's not in /usr/sbin/, you'll need to modify the widget
   # Edit: ~/.local/share/plasma/plasmoids/com.owljet.ups-status/contents/ui/main.qml
   # Change the path in the fetchUPSStatus() function
   ```

4. **UPS not connected**
   ```bash
   # Test if UPS is detected
   pwrstat -status

   # Should show UPS information
   ```

### Widget Not Appearing in Widget List

1. Restart Plasma Shell:
   ```bash
   kquitapp6 plasmashell && kstart6 plasmashell
   ```

2. Check if widget is installed:
   ```bash
   kpackagetool6 --show com.owljet.ups-status
   ```

3. Check for installation errors:
   ```bash
   journalctl -xe | grep plasma
   ```

### Refresh Not Working

1. Check refresh interval in configuration (must be between 5-300 seconds)
2. Verify pwrstat is working: `sudo /usr/sbin/pwrstat -status`
3. Check Plasma logs for errors:
   ```bash
   journalctl -f | grep plasmashell
   ```

### Permission Denied Errors

If you see "Permission denied" errors:

1. Verify sudo is configured:
   ```bash
   sudo -l | grep pwrstat
   ```

   Should show:
   ```
   (ALL) NOPASSWD: /usr/sbin/pwrstat
   ```

2. Check file permissions:
   ```bash
   ls -l /usr/sbin/pwrstat
   # Should be executable: -rwxr-xr-x
   ```

3. If using a sudoers drop-in file:
   ```bash
   sudo chmod 0440 /etc/sudoers.d/pwrstat
   ```

## Technical Details

### Architecture
- **Language**: QML + JavaScript
- **Framework**: KDE Plasma 6 Declarative Applet
- **Data Source**: Plasma5Support DataSource (executable engine)
- **Configuration**: KConfig XML schema

### File Structure
```
plasma-ups-status/
├── metadata.json                    # Widget metadata
├── contents/
│   ├── ui/
│   │   ├── main.qml                # Main applet logic
│   │   ├── CompactRepresentation.qml   # Panel widget UI
│   │   ├── FullRepresentation.qml      # Popup UI
│   │   └── configGeneral.qml       # Configuration UI
│   └── config/
│       ├── config.qml              # Configuration page definition
│       └── main.xml                # Configuration schema
├── install.sh                      # Installation script
├── uninstall.sh                    # Removal script
└── README.md                       # This file
```

### Configuration Storage
Settings are stored in:
```
~/.config/plasma-org.kde.plasma.desktop-appletsrc
```

### Parsed UPS Fields
The widget parses and displays:
- Model Name
- Firmware Number
- State (Normal, On Battery, etc.)
- Battery Capacity (percentage)
- Remaining Runtime
- Load (Watts and Percentage)
- Line Interaction
- Test Result
- Last Power Event
- Utility Voltage
- Output Voltage

## Contributing

This widget is part of the ups-details project, which provides UPS monitoring for multiple desktop environments:
- GNOME Shell Extension
- COSMIC Desktop Applet
- Plasma 6 Widget (this project)

## License

GPL-3.0+

## Support

For issues, questions, or contributions, please refer to the main project repository.

## Credits

Inspired by and based on:
- GNOME UPS Status Extension
- COSMIC UPS Status Applet

Built with ❤️ for the KDE Plasma community.
