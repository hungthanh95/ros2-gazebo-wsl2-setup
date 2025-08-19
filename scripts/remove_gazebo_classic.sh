#!/bin/bash

# Script to completely remove Gazebo Classic and install Gazebo Garden
echo "🗑️ Completely removing Gazebo Classic..."

# Stop any running Gazebo processes
echo "[INFO] Stopping any running Gazebo processes..."
pkill -f gazebo || true
pkill -f gzserver || true
pkill -f gzclient || true

# Wait a moment for processes to stop
sleep 2

# Remove all Gazebo Classic packages
echo "[INFO] Removing all Gazebo Classic packages..."
sudo apt-get remove --purge -y \
    gazebo11* \
    libgazebo11* \
    gazebo* \
    libgazebo* \
    ros-humble-gazebo* \
    || true

# Remove any leftover configuration files
echo "[INFO] Cleaning up configuration files..."
sudo apt-get autoremove -y || true
sudo apt-get autoclean || true

# Clear dpkg cache for gazebo packages
echo "[INFO] Clearing package cache..."
sudo dpkg --configure -a || true

# Update package lists
echo "[INFO] Updating package lists..."
sudo apt update

# Now install Gazebo Garden cleanly
echo "[INFO] Installing Gazebo Garden..."
sudo apt install -y gz-garden

# Verify installation
echo "[INFO] Verifying Gazebo Garden installation..."
if command -v gz &> /dev/null; then
    echo "[SUCCESS] Gazebo Garden installed successfully!"
    gz --version
else
    echo "[ERROR] Gazebo Garden installation failed!"
    exit 1
fi

# Try to install ROS2-Gazebo bridge packages
echo "[INFO] Installing ROS2-Gazebo bridge packages..."
sudo apt install -y \
    ros-humble-ros-gz-bridge \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-interfaces \
    || echo "[WARNING] Some ROS2-Gazebo bridge packages may not be available"

echo "[SUCCESS] Gazebo setup completed!"
echo ""
echo "Next steps:"
echo "1. Setup X11 server (VcXsrv) for GUI support"
echo "2. Test Gazebo with: gz sim"
echo "3. Test ROS2 integration"
