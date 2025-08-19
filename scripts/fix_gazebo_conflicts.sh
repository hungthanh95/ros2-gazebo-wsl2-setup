#!/bin/bash

# Quick fix for Gazebo conflicts
# Run this to resolve Gazebo Classic vs Gazebo Garden conflicts

echo "🔧 Fixing Gazebo conflicts..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Stop any running processes
print_status "Stopping any running Gazebo processes..."
sudo pkill -f gazebo || true
sudo pkill -f gz || true

# Remove conflicting packages
print_status "Removing Gazebo Classic packages..."
sudo apt remove -y \
    gazebo11 \
    gazebo11-* \
    libgazebo11-* \
    gazebo \
    gazebo-* \
    libgazebo-* \
    ros-humble-gazebo-ros-pkgs \
    ros-humble-gazebo-plugins \
    ros-humble-gazebo-ros2-control \
    ros-humble-gazebo-dev || true

print_status "Cleaning up..."
sudo apt autoremove -y
sudo apt autoclean

# Update package lists
print_status "Updating package lists..."
sudo apt update

# Try to install Gazebo Garden again
print_status "Installing Gazebo Garden..."
sudo apt install -y gz-garden

if [ $? -eq 0 ]; then
    print_success "Gazebo Garden installed successfully!"
else
    print_error "Failed to install Gazebo Garden"
    exit 1
fi

# Install ROS2-Gazebo bridge (newer version)
print_status "Installing ROS2-Gazebo integration..."
sudo apt install -y \
    ros-humble-ros-gz-bridge \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-image \
    ros-humble-ros-gz-interfaces || {
        print_warning "Some ROS2-Gazebo packages failed to install. This is normal."
        print_warning "You can still use Gazebo Garden standalone."
    }

# Test installation
print_status "Testing Gazebo installation..."
if command -v gz &> /dev/null; then
    print_success "Gazebo Garden is ready!"
    gz --version
else
    print_error "Gazebo installation failed"
    exit 1
fi

# Setup environment
print_status "Setting up environment..."
if ! grep -q "export GAZEBO_MODEL_PATH" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# Gazebo Garden Environment" >> ~/.bashrc
    echo "export GZ_SIM_RESOURCE_PATH=/opt/ros/humble/share" >> ~/.bashrc
fi

print_success "Environment configured"

echo ""
echo "🎉 Gazebo Garden setup completed!"
echo ""
echo "✅ What works now:"
echo "   - gz sim                    # Start Gazebo Garden"
echo "   - gz sim shapes.sdf         # Load demo world"
echo "   - gz sim --list             # List available worlds"
echo ""
echo "⚠️  Note: Some ROS2-Gazebo integration may be limited"
echo "   You can use Gazebo Garden standalone for now"
echo ""
echo "🔧 To test:"
echo "   source ~/.bashrc"
echo "   gz sim"
