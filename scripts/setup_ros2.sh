#!/bin/bash

# ROS2 Humble Setup Script for WSL2
# Author: GitHub Copilot
# Date: $(date)

set -e  # Exit on any error

echo "🚀 Starting ROS2 Humble setup on WSL2..."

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

# Check if running in WSL
if ! grep -qi "microsoft\|wsl" /proc/version; then
    print_error "This script is designed for WSL2. Please run it inside WSL2."
    exit 1
fi

print_status "Detected WSL2 environment. Proceeding with ROS2 setup..."

# Update system
print_status "Updating system packages..."
sudo apt update && sudo apt upgrade -y
print_success "System updated successfully"

# Install essential packages
print_status "Installing essential packages..."
sudo apt install -y \
    locales \
    software-properties-common \
    curl \
    wget \
    git \
    vim \
    nano \
    tree \
    htop \
    build-essential \
    python3-pip \
    python3-dev
print_success "Essential packages installed"

# Setup locale
print_status "Setting up locale..."
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
print_success "Locale configured"

# Add ROS2 repository
print_status "Adding ROS2 repository..."
sudo add-apt-repository universe -y
sudo apt update

# Add ROS2 GPG key
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

# Add ROS2 repository to sources list
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

sudo apt update
print_success "ROS2 repository added"

# Install ROS2 Humble
print_status "Installing ROS2 Humble Desktop (this may take a while)..."
sudo apt install -y ros-humble-desktop
print_success "ROS2 Humble installed"

# Install additional ROS2 tools
print_status "Installing ROS2 development tools..."
sudo apt install -y \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-rosinstall \
    python3-rosinstall-generator \
    python3-wstool \
    python3-argcomplete
print_success "ROS2 development tools installed"

# Initialize rosdep
print_status "Initializing rosdep..."
if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then
    sudo rosdep init
fi
rosdep update
print_success "rosdep initialized"

# Setup environment in bashrc
print_status "Setting up ROS2 environment..."
if ! grep -q "source /opt/ros/humble/setup.bash" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# ROS2 Humble setup" >> ~/.bashrc
    echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
fi

# Source ROS2 setup
source /opt/ros/humble/setup.bash
print_success "ROS2 environment configured"

# Create ROS2 workspace
WORKSPACE_DIR="$HOME/ros2_ws"
print_status "Creating ROS2 workspace at $WORKSPACE_DIR..."
mkdir -p $WORKSPACE_DIR/src
cd $WORKSPACE_DIR

# Build workspace
print_status "Building workspace..."
colcon build
print_success "Workspace built successfully"

# Add workspace to bashrc
if ! grep -q "source $WORKSPACE_DIR/install/setup.bash" ~/.bashrc; then
    echo "source $WORKSPACE_DIR/install/setup.bash" >> ~/.bashrc
fi

# Source workspace
source $WORKSPACE_DIR/install/setup.bash
print_success "Workspace environment configured"

# Create sample packages
print_status "Creating sample packages..."
cd $WORKSPACE_DIR/src

# Python package
ros2 pkg create --build-type ament_python my_python_package --dependencies rclpy std_msgs

# C++ package
ros2 pkg create --build-type ament_cmake my_cpp_package --dependencies rclcpp std_msgs

cd $WORKSPACE_DIR
colcon build
source install/setup.bash
print_success "Sample packages created and built"

# Test installation
print_status "Testing ROS2 installation..."
ros2 --version
if [ $? -eq 0 ]; then
    print_success "ROS2 installation test passed"
else
    print_error "ROS2 installation test failed"
    exit 1
fi

# Create VS Code settings
print_status "Creating VS Code settings..."
mkdir -p $WORKSPACE_DIR/.vscode

cat > $WORKSPACE_DIR/.vscode/settings.json << EOF
{
    "python.defaultInterpreterPath": "/usr/bin/python3",
    "python.terminal.activateEnvironment": false,
    "cmake.configureOnOpen": false,
    "ros.distro": "humble",
    "C_Cpp.default.intelliSenseMode": "gcc-x64",
    "C_Cpp.default.compilerPath": "/usr/bin/gcc",
    "C_Cpp.default.cStandard": "c11",
    "C_Cpp.default.cppStandard": "c++17",
    "C_Cpp.default.includePath": [
        "/opt/ros/humble/include/**",
        "\${workspaceFolder}/src/**",
        "\${workspaceFolder}/install/**"
    ],
    "files.associations": {
        "*.launch": "xml",
        "*.xacro": "xml",
        "*.urdf": "xml",
        "*.sdf": "xml"
    },
    "search.exclude": {
        "**/build": true,
        "**/install": true,
        "**/log": true
    }
}
EOF

cat > $WORKSPACE_DIR/.vscode/tasks.json << EOF
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "colcon build",
            "type": "shell",
            "command": "colcon",
            "args": ["build"],
            "group": {
                "kind": "build",
                "isDefault": true
            },
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        },
        {
            "label": "colcon build current package",
            "type": "shell",
            "command": "colcon",
            "args": ["build", "--packages-select", "\${input:packageName}"],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        },
        {
            "label": "colcon test",
            "type": "shell",
            "command": "colcon",
            "args": ["test"],
            "group": "test",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        }
    ],
    "inputs": [
        {
            "id": "packageName",
            "type": "promptString",
            "description": "Package name to build"
        }
    ]
}
EOF

cat > $WORKSPACE_DIR/.vscode/c_cpp_properties.json << EOF
{
    "configurations": [
        {
            "name": "ROS2",
            "includePath": [
                "\${workspaceFolder}/**",
                "/opt/ros/humble/include/**"
            ],
            "defines": [],
            "compilerPath": "/usr/bin/gcc",
            "cStandard": "c11",
            "cppStandard": "c++17",
            "intelliSenseMode": "gcc-x64"
        }
    ],
    "version": 4
}
EOF

print_success "VS Code configuration created"

# Final instructions
echo ""
echo "🎉 ROS2 Humble setup completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Restart your terminal or run: source ~/.bashrc"
echo "2. Test the installation:"
echo "   Terminal 1: ros2 run demo_nodes_cpp talker"
echo "   Terminal 2: ros2 run demo_nodes_py listener"
echo "3. Open VS Code in your workspace:"
echo "   cd $WORKSPACE_DIR && code ."
echo ""
echo "📁 Your ROS2 workspace is located at: $WORKSPACE_DIR"
echo "📦 Sample packages created:"
echo "   - my_python_package (Python)"
echo "   - my_cpp_package (C++)"
echo ""
echo "🔗 Useful commands:"
echo "   - Build workspace: colcon build"
echo "   - Build specific package: colcon build --packages-select <package_name>"
echo "   - Clean build: rm -rf build install log && colcon build"
echo "   - Source workspace: source install/setup.bash"
echo ""
print_success "Happy coding with ROS2! 🤖"
