#!/bin/bash

# Script để test Gazebo GUI sau khi setup X11
echo "🤖 Testing Gazebo GUI with X11..."

# Source ROS2 environment
source /opt/ros/humble/setup.bash

# Setup X11 display
export DISPLAY=$(ip route list default | awk '{print $3}'):0.0
echo "[INFO] DISPLAY set to: $DISPLAY"

# Check if X11 is working
echo "[INFO] Testing X11 connection first..."
timeout 5s xclock &
XCLOCK_PID=$!
sleep 2

if ps -p $XCLOCK_PID > /dev/null 2>&1; then
    echo "✅ X11 connection working"
    kill $XCLOCK_PID 2>/dev/null
    
    echo ""
    echo "🚀 Starting Gazebo GUI test..."
    echo "This will open Gazebo with an empty world."
    echo "Close Gazebo window to continue..."
    echo ""
    
    # Start Gazebo with GUI
    gz sim empty.sdf
    
    echo ""
    echo "✅ Gazebo GUI test completed!"
    echo ""
    echo "🎯 Next steps:"
    echo "1. Try different worlds: gz sim shapes.sdf"
    echo "2. Test ROS2 integration: ros2 run ros_gz_bridge parameter_bridge"
    echo "3. Create your first robot model!"
    
else
    echo "❌ X11 connection failed"
    echo ""
    echo "🔧 Troubleshooting steps:"
    echo "1. Install and start VcXsrv on Windows:"
    echo "   - Download: https://sourceforge.net/projects/vcxsrv/"
    echo "   - Configure with 'Disable access control' enabled"
    echo "   - Allow through Windows Firewall (both Private and Public)"
    echo ""
    echo "2. Check Windows Firewall settings"
    echo "3. Restart VcXsrv and try again"
    echo ""
    echo "📖 See VCXSRV_SETUP_GUIDE.md for detailed instructions"
fi
