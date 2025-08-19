#!/bin/bash

# Script để setup X11 environment cho Gazebo GUI
echo "🖥️ Setting up X11 environment for Gazebo GUI..."

# Kiểm tra nếu x11-apps đã được cài đặt
if ! command -v xclock &> /dev/null; then
    echo "[INFO] Installing x11-apps for testing..."
    sudo apt update
    sudo apt install -y x11-apps
fi

# Tự động detect Windows host IP
WINDOWS_HOST=$(ip route list default | awk '{print $3}')
echo "[INFO] Windows host detected: $WINDOWS_HOST"

# Set DISPLAY environment variable
export DISPLAY=$WINDOWS_HOST:0.0
echo "[INFO] DISPLAY set to: $DISPLAY"

# Test connectivity to Windows host
echo "[INFO] Testing connectivity to Windows host..."
if ping -c 1 $WINDOWS_HOST > /dev/null 2>&1; then
    echo "✅ Can reach Windows host at $WINDOWS_HOST"
else
    echo "❌ Cannot reach Windows host. Check network settings."
    exit 1
fi

# Add to bashrc for persistence
if ! grep -q "export DISPLAY=" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# X11 forwarding for GUI applications" >> ~/.bashrc
    echo "export DISPLAY=\$(ip route list default | awk '{print \$3}'):0.0" >> ~/.bashrc
    echo "export LIBGL_ALWAYS_INDIRECT=1" >> ~/.bashrc
    echo "[INFO] Added DISPLAY settings to ~/.bashrc"
else
    echo "[INFO] DISPLAY settings already in ~/.bashrc"
fi

# Test X11 connection
echo ""
echo "🧪 Testing X11 connection..."
echo "IMPORTANT: Make sure VcXsrv is running on Windows first!"
echo ""
echo "Starting xclock test in 3 seconds..."
sleep 3

# Test with xclock
xclock &
XCLOCK_PID=$!
sleep 2

# Check if xclock is still running (means X11 works)
if ps -p $XCLOCK_PID > /dev/null 2>&1; then
    echo "✅ X11 connection successful! You should see a clock window on Windows."
    echo ""
    echo "🚀 Ready to test Gazebo GUI!"
    echo "Run: gz sim"
    kill $XCLOCK_PID 2>/dev/null
else
    echo "❌ X11 connection failed. Please check:"
    echo "1. VcXsrv is running on Windows"
    echo "2. 'Disable access control' is enabled in VcXsrv"
    echo "3. Windows Firewall allows VcXsrv"
fi

echo ""
echo "📖 For detailed X11 setup instructions, see: gazebo_gui_setup.md"
