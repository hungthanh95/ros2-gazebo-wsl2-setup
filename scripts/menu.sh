#!/bin/bash

# ROS2 + Gazebo Menu Script
clear
echo "🤖 ROS2 + GAZEBO SIMULATION MENU"
echo "================================="
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if running in WSL
if [[ -f /proc/version ]] && grep -q Microsoft /proc/version; then
    echo "✅ Running in WSL2"
else
    echo "⚠️  Not running in WSL2"
fi

# Check ROS2
if command -v ros2 &> /dev/null; then
    echo "✅ ROS2 Humble available"
else
    echo "❌ ROS2 not found"
fi

# Check Gazebo
if command -v gz &> /dev/null; then
    echo "✅ Gazebo Garden available"
else
    echo "❌ Gazebo not found"
fi

echo ""
echo "📋 SELECT AN OPTION:"
echo ""
echo "0. 🚀 COMPLETE SETUP (All-in-one)"
echo "1. 🔧 Setup X11 (for GUI)"
echo "2. 🧪 Test X11 connection"
echo "3. 🚀 Test Gazebo GUI"
echo "4. 🏗️  Create Robot Workspace"
echo "5. 📊 System Status Check"
echo "6. 📚 View Documentation"
echo "7. 🚪 Exit"
echo ""

read -p "Enter choice [0-7]: " choice

case $choice in
    0)
        echo ""
        echo "🚀 Running complete setup..."
        "$SCRIPT_DIR/complete_setup.sh"
        ;;
    1)
        echo ""
        echo "🔧 Setting up X11 environment..."
        "$SCRIPT_DIR/setup_x11.sh"
        ;;
    2)
        echo ""
        echo "🧪 Testing X11 connection..."
        export DISPLAY=$(ip route list default | awk '{print $3}'):0.0
        echo "DISPLAY: $DISPLAY"
        xclock &
        echo "If you see a clock window on Windows, X11 is working!"
        ;;
    3)
        echo ""
        echo "🚀 Testing Gazebo GUI..."
        "$SCRIPT_DIR/test_gazebo_gui.sh"
        ;;
    4)
        echo ""
        echo "🏗️ Creating Robot Workspace..."
        "$SCRIPT_DIR/create_robot_workspace.sh"
        ;;
    5)
        echo ""
        echo "📊 System Status:"
        echo "=================="
        echo "ROS2 Version: $(ros2 --version 2>/dev/null || echo 'Not available')"
        echo "Gazebo Version: $(gz sim --version 2>/dev/null | head -1 || echo 'Not available')"
        echo "DISPLAY: ${DISPLAY:-Not set}"
        echo "Host IP: $(ip route list default | awk '{print $3}' 2>/dev/null || echo 'Not available')"
        echo ""
        echo "ROS2-Gazebo Packages:"
        source /opt/ros/humble/setup.bash 2>/dev/null
        ros2 pkg list | grep gz 2>/dev/null || echo "No gz packages found"
        ;;
    6)
        echo ""
        echo "📚 Available Documentation:"
        echo "==========================="
        echo "• docs/FINAL_USAGE_GUIDE.md - Complete usage guide"
        echo "• docs/VCXSRV_SETUP_GUIDE.md - X11 server setup"
        echo "• docs/GAZEBO_SETUP_COMPLETE.md - Gazebo usage"
        echo "• docs/gazebo_gui_setup.md - GUI troubleshooting"
        echo ""
        echo "📁 Scripts available:"
        ls -la "$SCRIPT_DIR"/*.sh 2>/dev/null | awk '{print "• " $9 " - " $5 " bytes"}' || echo "Scripts not found"
        ;;
    7)
        echo ""
        echo "🚪 Goodbye! Happy robot simulation!"
        exit 0
        ;;
    *)
        echo ""
        echo "❌ Invalid choice. Please try again."
        ;;
esac

echo ""
echo "Press Enter to return to menu..."
read
exec "$0"  # Restart menu
