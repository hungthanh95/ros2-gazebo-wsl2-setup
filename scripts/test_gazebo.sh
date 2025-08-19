#!/bin/bash

# Quick test script for Gazebo Garden with ROS2 Humble
echo "🧪 Testing Gazebo Garden with ROS2 Humble..."

# Source ROS2
source /opt/ros/humble/setup.bash

echo "[INFO] Testing Gazebo version..."
gz sim --version

echo ""
echo "[INFO] Testing ROS2-Gazebo packages..."
ros2 pkg list | grep gz

echo ""
echo "[INFO] Checking available Gazebo worlds..."
gz fuel world list | head -5

echo ""
echo "[SUCCESS] All tests completed!"
echo ""
echo "Next steps:"
echo "1. Setup X11 server (VcXsrv) on Windows"
echo "2. Test GUI with: gz sim"
echo "3. Create robot simulation workspace"
echo ""
echo "📖 See GAZEBO_SETUP_COMPLETE.md for detailed instructions"
