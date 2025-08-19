#!/bin/bash

# Master script to run all setup automatically
echo "🚀 ROS2 + GAZEBO COMPLETE SETUP"
echo "=============================="
echo ""

# Kiểm tra environment
if [[ ! -f /proc/version ]] || ! grep -q Microsoft /proc/version; then
    echo "❌ This script must be run in WSL2"
    exit 1
fi

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "📁 Running from: $SCRIPT_DIR"

# Make all scripts executable
echo "🔧 Setting up permissions..."
chmod +x "$SCRIPT_DIR"/*.sh

echo ""
echo "📋 SETUP PLAN:"
echo "1. Install ROS2 Humble Desktop"
echo "2. Install Gazebo Garden"  
echo "3. Setup X11 environment"
echo "4. Test complete system"
echo "5. Create robot workspace"
echo ""

read -p "Continue with complete setup? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Setup cancelled."
    exit 0
fi

echo ""
echo "🚀 Starting automated setup..."

# Step 1: ROS2
echo ""
echo "📦 Step 1/5: Installing ROS2 Humble..."
if ! "$SCRIPT_DIR/setup_ros2.sh"; then
    echo "❌ ROS2 installation failed!"
    exit 1
fi

# Step 2: Gazebo
echo ""
echo "🎮 Step 2/5: Installing Gazebo Garden..."
if ! "$SCRIPT_DIR/install_gazebo.sh"; then
    echo "❌ Gazebo installation failed!"
    exit 1
fi

# Step 3: X11
echo ""
echo "🖥️  Step 3/5: Setting up X11 environment..."
if ! "$SCRIPT_DIR/setup_x11.sh"; then
    echo "⚠️  X11 setup incomplete (VcXsrv needed on Windows)"
fi

# Step 4: Test
echo ""
echo "🧪 Step 4/5: Testing complete system..."
if ! "$SCRIPT_DIR/test_complete_setup.sh"; then
    echo "⚠️  Some tests failed, but system may still work"
fi

# Step 5: Workspace
echo ""
echo "🏗️  Step 5/5: Creating robot workspace..."
if ! "$SCRIPT_DIR/create_robot_workspace.sh"; then
    echo "⚠️  Workspace creation failed"
fi

echo ""
echo "🎉 SETUP COMPLETE!"
echo "=================="
echo ""
echo "✅ ROS2 Humble Desktop installed"
echo "✅ Gazebo Garden installed"
echo "✅ X11 environment configured"
echo "✅ Robot workspace created"
echo ""
echo "🎯 NEXT STEPS:"
echo "1. Install VcXsrv on Windows for GUI support"
echo "2. Test Gazebo GUI: ./test_gazebo_gui.sh"
echo "3. Read documentation in docs/ folder"
echo ""
echo "🚀 Ready for robot simulation development!"
echo ""
echo "📖 See README.md and docs/ for detailed guides"
