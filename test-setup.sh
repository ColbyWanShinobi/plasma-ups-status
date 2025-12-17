#!/bin/bash

# Test script to verify UPS Status widget setup

echo "=========================================="
echo "UPS Status Widget Setup Test"
echo "=========================================="
echo ""

EXIT_CODE=0

# Test 1: Check if pwrstat is installed
echo "[1/5] Checking if pwrstat is installed..."
if command -v pwrstat &> /dev/null; then
    PWRSTAT_PATH=$(which pwrstat)
    echo "✓ pwrstat found at: $PWRSTAT_PATH"
else
    echo "✗ pwrstat NOT FOUND"
    echo "    Please install CyberPower PowerPanel"
    echo "    Visit: https://www.cyberpowersystems.com/products/software/power-panel-personal/"
    PWRSTAT_PATH="/usr/sbin/pwrstat"  # fallback for error messages
    EXIT_CODE=1
fi
echo ""

# Test 2: Check pwrstat accessibility
echo "[2/5] Checking pwrstat accessibility..."
if [ -n "$PWRSTAT_PATH" ] && [ -f "$PWRSTAT_PATH" ]; then
    echo "✓ pwrstat is accessible at: $PWRSTAT_PATH"
else
    echo "✗ pwrstat not accessible"
    EXIT_CODE=1
fi
echo ""

# Test 3: Check if UPS is connected
echo "[3/5] Checking if UPS is detected..."
if command -v pwrstat &> /dev/null; then
    # Try with sudo first (since pwrstat usually requires root)
    if sudo pwrstat -status &> /dev/null 2>&1; then
        echo "✓ UPS is detected and responding"
        echo ""
        echo "UPS Status:"
        sudo pwrstat -status | head -n 15
    else
        echo "✗ UPS not detected or not responding"
        echo "    Make sure your UPS is connected via USB"
        echo "    Note: This test may ask for your sudo password"
        EXIT_CODE=1
    fi
else
    echo "⊘ Skipped (pwrstat not installed)"
fi
echo ""

# Test 4: Check sudo configuration
echo "[4/5] Checking sudo configuration..."
if timeout 2 sudo -n "$PWRSTAT_PATH" -status &> /dev/null 2>&1; then
    echo "✓ Sudo is configured correctly (passwordless access)"
else
    echo "✗ Sudo is NOT configured for passwordless access"
    echo "    The widget requires passwordless sudo access to pwrstat"
    echo ""
    echo "    To configure, run: sudo visudo"
    echo "    Add this line: $USER ALL=(ALL) NOPASSWD: $PWRSTAT_PATH"
    echo ""
    echo "    See README.md for detailed instructions"
    EXIT_CODE=1
fi
echo ""

# Test 5: Check if Plasma 6 is installed
echo "[5/5] Checking Plasma 6 installation..."
if command -v kpackagetool6 &> /dev/null; then
    echo "✓ Plasma 6 tools found"

    # Check if widget is installed
    if kpackagetool6 --type Plasma/Applet --show com.owljet.ups-status &> /dev/null 2>&1; then
        echo "✓ UPS Status widget is installed"
    else
        echo "⚠ UPS Status widget is not installed yet"
        echo "    Run ./install.sh to install"
    fi
else
    echo "✗ Plasma 6 tools not found"
    echo "    This widget requires KDE Plasma 6"
    EXIT_CODE=1
fi
echo ""

# Summary
echo "=========================================="
if [ $EXIT_CODE -eq 0 ]; then
    echo "✓ All tests passed!"
    echo ""
    echo "Your system is ready for the UPS Status widget."
    echo ""
    if ! kpackagetool6 --show com.owljet.ups-status &> /dev/null 2>&1; then
        echo "Next step: Run ./install.sh to install the widget"
    else
        echo "Widget is installed and ready to use!"
    fi
else
    echo "⚠ Some tests failed"
    echo ""
    echo "Please address the issues above before using the widget."
    echo "See README.md for detailed setup instructions."
fi
echo "=========================================="
echo ""

exit $EXIT_CODE
