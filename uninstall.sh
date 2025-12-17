#!/bin/bash

# Uninstallation script for UPS Status Plasma Widget

set -e

WIDGET_NAME="com.owljet.ups-status"

echo "=========================================="
echo "UPS Status Plasma Widget Removal"
echo "=========================================="
echo ""

# Check if kpackagetool6 exists
if ! command -v kpackagetool6 &> /dev/null; then
    echo "Error: kpackagetool6 not found!"
    echo "Please install Plasma 6 development tools."
    exit 1
fi

# Check if widget is installed
if ! kpackagetool6 --type Plasma/Applet --show "$WIDGET_NAME" &> /dev/null; then
    echo "Widget is not installed."
    exit 0
fi

echo "Removing widget..."
kpackagetool6 --type Plasma/Applet --remove "$WIDGET_NAME"

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Widget removed successfully!"
    echo ""
    echo "Note: Any instances of the widget on your panels have been removed."
    echo "The configuration will be preserved in case you reinstall."
else
    echo ""
    echo "Error: Failed to remove widget."
    exit 1
fi

echo ""
echo "=========================================="
echo "Cleanup (Optional):"
echo "=========================================="
echo "To completely remove all configuration:"
echo "  rm -rf ~/.config/plasma-org.kde.plasma.desktop-appletsrc.bak"
echo "  # Then restart Plasma"
echo ""
echo "To remove sudoers entry:"
echo "  sudo visudo"
echo "  # Remove the line: $USER ALL=(ALL) NOPASSWD: /usr/sbin/pwrstat"
echo ""
