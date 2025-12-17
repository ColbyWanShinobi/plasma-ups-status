#!/bin/bash

# Installation script for UPS Status Plasma Widget

set -e

WIDGET_NAME="com.owljet.ups-status"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "UPS Status Plasma Widget Installation"
echo "=========================================="
echo ""

# Check if kpackagetool6 exists
if ! command -v kpackagetool6 &> /dev/null; then
    echo "Error: kpackagetool6 not found!"
    echo "Please install Plasma 6 development tools."
    exit 1
fi

# Check if pwrstat is installed and get its path
if command -v pwrstat &> /dev/null; then
    PWRSTAT_PATH=$(which pwrstat)
else
    echo "Warning: pwrstat command not found!"
    echo "Please install CyberPower PowerPanel (pwrstat) for this widget to work."
    echo "Visit: https://www.cyberpowersystems.com/products/software/power-panel-personal/"
    echo ""
    PWRSTAT_PATH="/usr/sbin/pwrstat"  # fallback for the example
fi

# Check if widget is already installed
if kpackagetool6 --type Plasma/Applet --show "$WIDGET_NAME" &> /dev/null; then
    echo "Widget is already installed. Upgrading..."
    kpackagetool6 --type Plasma/Applet --upgrade "$SCRIPT_DIR"
    if [ $? -eq 0 ]; then
        echo ""
        echo "✓ Widget upgraded successfully!"
    else
        echo ""
        echo "Error: Failed to upgrade widget."
        exit 1
    fi
else
    echo "Installing widget..."
    kpackagetool6 --type Plasma/Applet --install "$SCRIPT_DIR"
    if [ $? -eq 0 ]; then
        echo ""
        echo "✓ Widget installed successfully!"
    else
        echo ""
        echo "Error: Failed to install widget."
        exit 1
    fi
fi

echo ""
echo "=========================================="
echo "Next Steps:"
echo "=========================================="
echo "1. Right-click on your Plasma panel"
echo "2. Select 'Add Widgets...'"
echo "3. Search for 'UPS Status'"
echo "4. Drag the widget to your panel"
echo ""
echo "IMPORTANT: Configure sudo access for pwrstat"
echo "See README.md for detailed instructions"
echo ""
echo "Quick setup:"
echo "  sudo visudo"
echo "Add this line:"
echo "  $USER ALL=(ALL) NOPASSWD: $PWRSTAT_PATH"
echo ""
