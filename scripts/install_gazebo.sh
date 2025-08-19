#!/bin/bash

# Gazebo Installation Script for ROS2 Humble
# Author: GitHub Copilot
# Date: $(date)

set -e  # Exit on any error

echo "🚀 Installing Gazebo for ROS2 Humble..."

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

print_status "Detected WSL2 environment. Proceeding with Gazebo installation..."

# Update system first
print_status "Updating system packages..."
sudo apt update && sudo apt upgrade -y
print_success "System updated"

# Install Gazebo Garden (latest LTS compatible with ROS2 Humble)
print_status "Installing Gazebo Garden..."

# Check for existing Gazebo Classic and remove if necessary
print_status "Checking for Gazebo Classic conflicts..."
if dpkg -l | grep -q "gazebo.*11"; then
    print_warning "Found Gazebo Classic 11.x installed. This conflicts with Gazebo Garden."
    print_status "Removing Gazebo Classic packages..."
    
    sudo apt remove -y \
        gazebo11 \
        gazebo11-* \
        libgazebo11-* \
        gazebo \
        gazebo-* \
        libgazebo-* || true
    
    sudo apt autoremove -y
    print_success "Gazebo Classic removed"
fi

# Add Gazebo repository
sudo wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null

sudo apt update

# Install Gazebo Garden
sudo apt install -y gz-garden

print_success "Gazebo Garden installed"

# Install ROS2-Gazebo bridge and plugins
print_status "Installing ROS2-Gazebo integration packages..."

sudo apt install -y \
    ros-humble-gazebo-ros-pkgs \
    ros-humble-gazebo-plugins \
    ros-humble-gazebo-ros2-control \
    ros-humble-gazebo-dev \
    ros-humble-ros-gz-bridge \
    ros-humble-ros-gz-sim \
    ros-humble-ros-gz-image \
    ros-humble-ros-gz-interfaces

print_success "ROS2-Gazebo integration installed"

# Install additional simulation packages
print_status "Installing additional simulation packages..."

sudo apt install -y \
    ros-humble-robot-state-publisher \
    ros-humble-joint-state-publisher \
    ros-humble-joint-state-publisher-gui \
    ros-humble-xacro \
    ros-humble-urdf \
    ros-humble-tf2-tools \
    ros-humble-rviz2

print_success "Additional simulation packages installed"

# Install robot simulation packages
print_status "Installing robot simulation packages..."

sudo apt install -y \
    ros-humble-turtlebot3 \
    ros-humble-turtlebot3-simulations \
    ros-humble-turtlebot3-gazebo \
    ros-humble-nav2-bringup \
    ros-humble-navigation2

print_success "Robot simulation packages installed"

# Setup X11 forwarding for GUI (if needed)
print_status "Setting up GUI support..."

# Add environment variables for GUI
if ! grep -q "DISPLAY" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# GUI Support for WSL2" >> ~/.bashrc
    echo "export DISPLAY=\$(cat /etc/resolv.conf | grep nameserver | awk '{print \$2; exit;}'):0.0" >> ~/.bashrc
    echo "export LIBGL_ALWAYS_INDIRECT=1" >> ~/.bashrc
fi

# Setup Gazebo environment
if ! grep -q "GAZEBO" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# Gazebo Environment" >> ~/.bashrc
    echo "export GAZEBO_MODEL_PATH=\$GAZEBO_MODEL_PATH:/opt/ros/humble/share/gazebo_plugins/models" >> ~/.bashrc
    echo "export GAZEBO_PLUGIN_PATH=\$GAZEBO_PLUGIN_PATH:/opt/ros/humble/lib" >> ~/.bashrc
fi

# Setup TurtleBot3 model
if ! grep -q "TURTLEBOT3_MODEL" ~/.bashrc; then
    echo "export TURTLEBOT3_MODEL=waffle_pi" >> ~/.bashrc
fi

print_success "Environment variables configured"

# Create Gazebo models directory in workspace
print_status "Setting up Gazebo workspace..."

WORKSPACE_DIR="$HOME/ros2_ws"
MODELS_DIR="$WORKSPACE_DIR/gazebo_models"

mkdir -p $MODELS_DIR
mkdir -p $WORKSPACE_DIR/src/simulation

# Download some example models
print_status "Downloading example models..."

cd $MODELS_DIR

# Create a simple world file
cat > $WORKSPACE_DIR/src/simulation/empty_world.sdf << 'EOF'
<?xml version="1.0" ?>
<sdf version="1.8">
  <world name="empty_world">
    <physics name="1ms" type="ignored">
      <max_step_size>0.001</max_step_size>
      <real_time_factor>1.0</real_time_factor>
    </physics>
    
    <plugin filename="libignition-gazebo-physics-system.so" name="ignition::gazebo::systems::Physics">
    </plugin>
    
    <plugin filename="libignition-gazebo-user-commands-system.so" name="ignition::gazebo::systems::UserCommands">
    </plugin>
    
    <plugin filename="libignition-gazebo-scene-broadcaster-system.so" name="ignition::gazebo::systems::SceneBroadcaster">
    </plugin>

    <light type="directional" name="sun">
      <cast_shadows>true</cast_shadows>
      <pose>0 0 10 0 0 0</pose>
      <diffuse>0.8 0.8 0.8 1</diffuse>
      <specular>0.2 0.2 0.2 1</specular>
      <attenuation>
        <range>1000</range>
        <constant>0.9</constant>
        <linear>0.01</linear>
        <quadratic>0.001</quadratic>
      </attenuation>
      <direction>-0.5 0.1 -0.9</direction>
    </light>

    <model name="ground_plane">
      <static>true</static>
      <link name="link">
        <collision name="collision">
          <geometry>
            <plane>
              <normal>0 0 1</normal>
            </plane>
          </geometry>
        </collision>
        <visual name="visual">
          <geometry>
            <plane>
              <normal>0 0 1</normal>
              <size>100 100</size>
            </plane>
          </geometry>
          <material>
            <ambient>0.8 0.8 0.8 1</ambient>
            <diffuse>0.8 0.8 0.8 1</diffuse>
            <specular>0.8 0.8 0.8 1</specular>
          </material>
        </visual>
      </link>
    </model>
  </world>
</sdf>
EOF

# Create launch file for Gazebo
mkdir -p $WORKSPACE_DIR/src/simulation/launch

cat > $WORKSPACE_DIR/src/simulation/launch/gazebo_world.launch.py << 'EOF'
#!/usr/bin/env python3

import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch_ros.actions import Node

def generate_launch_description():
    
    # Get the path to gazebo_ros package
    pkg_gazebo_ros = get_package_share_directory('gazebo_ros')
    
    # Path to the world file
    world_file = os.path.join(
        get_package_share_directory('simulation'),
        'empty_world.sdf'
    )
    
    # Gazebo launch
    gazebo = IncludeLaunchDescription(
        PythonLaunchDescriptionSource(
            os.path.join(pkg_gazebo_ros, 'launch', 'gazebo.launch.py')
        ),
        launch_arguments={'world': world_file}.items()
    )

    return LaunchDescription([
        gazebo
    ])
EOF

# Create package.xml for simulation package
cat > $WORKSPACE_DIR/src/simulation/package.xml << 'EOF'
<?xml version="1.0"?>
<?xml-model href="http://download.ros.org/schema/package_format3.xsd" schematypens="http://www.w3.org/2001/XMLSchema"?>
<package format="3">
  <name>simulation</name>
  <version>0.0.0</version>
  <description>Gazebo simulation package</description>
  <maintainer email="user@todo.todo">user</maintainer>
  <license>TODO: License declaration</license>

  <buildtool_depend>ament_cmake</buildtool_depend>

  <depend>gazebo_ros</depend>
  <depend>gazebo_plugins</depend>
  <depend>ros_gz_sim</depend>
  
  <test_depend>ament_lint_auto</test_depend>
  <test_depend>ament_lint_common</test_depend>

  <export>
    <build_type>ament_cmake</build_type>
  </export>
</package>
EOF

# Create CMakeLists.txt
cat > $WORKSPACE_DIR/src/simulation/CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.8)
project(simulation)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# find dependencies
find_package(ament_cmake REQUIRED)

# Install launch files
install(DIRECTORY
  launch
  DESTINATION share/${PROJECT_NAME}
)

# Install world files
install(FILES
  empty_world.sdf
  DESTINATION share/${PROJECT_NAME}
)

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
EOF

print_success "Simulation package created"

# Build the workspace
print_status "Building workspace with simulation package..."
cd $WORKSPACE_DIR
colcon build --packages-select simulation
source install/setup.bash

print_success "Workspace built successfully"

# Create test scripts
print_status "Creating test scripts..."

cat > $WORKSPACE_DIR/test_gazebo.sh << 'EOF'
#!/bin/bash

echo "Testing Gazebo installation..."
echo "================================"

# Source ROS2 environment
source /opt/ros/humble/setup.bash
source ~/ros2_ws/install/setup.bash

echo "1. Starting Gazebo Garden..."
gz sim &
sleep 5

echo "2. Testing Gazebo-ROS bridge..."
ros2 topic list | grep -i gazebo || echo "No Gazebo topics yet (normal if no simulation running)"

echo "3. Available Gazebo commands:"
echo "   gz sim empty.sdf - Start empty world"
echo "   ros2 launch gazebo_ros gazebo.launch.py - Start Gazebo with ROS2"
echo "   ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py - TurtleBot3 simulation"

echo "Test completed!"
EOF

chmod +x $WORKSPACE_DIR/test_gazebo.sh

cat > $WORKSPACE_DIR/run_turtlebot3_sim.sh << 'EOF'
#!/bin/bash

echo "Starting TurtleBot3 Gazebo Simulation..."
echo "======================================="

# Source environment
source /opt/ros/humble/setup.bash
source ~/ros2_ws/install/setup.bash

# Set TurtleBot3 model
export TURTLEBOT3_MODEL=waffle_pi

echo "Launching TurtleBot3 in Gazebo..."
ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py

echo "In another terminal, you can control the robot with:"
echo "ros2 run turtlebot3_teleop teleop_keyboard"
EOF

chmod +x $WORKSPACE_DIR/run_turtlebot3_sim.sh

print_success "Test scripts created"

# Final setup
print_status "Final setup and verification..."

# Source the environment
source ~/.bashrc
source /opt/ros/humble/setup.bash
source $WORKSPACE_DIR/install/setup.bash

# Test Gazebo installation
if command -v gz &> /dev/null; then
    print_success "Gazebo Garden installation verified"
else
    print_error "Gazebo installation failed"
    exit 1
fi

# Test ROS2-Gazebo integration
if ros2 pkg list | grep -q "gazebo_ros"; then
    print_success "ROS2-Gazebo integration verified"
else
    print_error "ROS2-Gazebo integration failed"
    exit 1
fi

echo ""
echo "🎉 Gazebo installation completed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Install X11 server on Windows (VcXsrv or X410) for GUI"
echo "2. Test Gazebo: ~/ros2_ws/test_gazebo.sh"
echo "3. Run TurtleBot3 simulation: ~/ros2_ws/run_turtlebot3_sim.sh"
echo ""
echo "🔧 Usage:"
echo "   gz sim                              # Start Gazebo Garden"
echo "   ros2 launch gazebo_ros gazebo.launch.py  # Start with ROS2"
echo "   ros2 launch simulation gazebo_world.launch.py  # Custom world"
echo ""
echo "📁 Files created:"
echo "   ~/ros2_ws/src/simulation/           # Simulation package"
echo "   ~/ros2_ws/test_gazebo.sh           # Test script"
echo "   ~/ros2_ws/run_turtlebot3_sim.sh    # TurtleBot3 simulation"
echo ""
print_success "Happy simulating! 🤖🌍"
