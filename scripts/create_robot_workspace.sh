#!/bin/bash

# Script để tạo robot simulation workspace
echo "🤖 Creating Robot Simulation Workspace..."

# Tạo workspace structure
WORKSPACE_DIR="$HOME/robot_simulation_ws"
echo "[INFO] Creating workspace at: $WORKSPACE_DIR"

mkdir -p $WORKSPACE_DIR/src
cd $WORKSPACE_DIR

# Source ROS2
source /opt/ros/humble/setup.bash

# Tạo package đầu tiên
echo "[INFO] Creating first robot package..."
cd src
ros2 pkg create --build-type ament_python my_first_robot \
    --dependencies rclpy geometry_msgs sensor_msgs ros_gz_bridge ros_gz_sim

# Tạo launch file đơn giản
mkdir -p my_first_robot/launch
cat > my_first_robot/launch/gazebo_sim.launch.py << 'EOF'
from launch import LaunchDescription
from launch_ros.actions import Node
from launch.actions import ExecuteProcess
import os

def generate_launch_description():
    return LaunchDescription([
        # Start Gazebo with empty world
        ExecuteProcess(
            cmd=['gz', 'sim', 'empty.sdf'],
            output='screen'
        ),
        
        # Start ROS2-Gazebo bridge
        Node(
            package='ros_gz_bridge',
            executable='parameter_bridge',
            name='ros_gz_bridge',
            output='screen',
            parameters=[{
                'use_sim_time': True
            }]
        ),
    ])
EOF

# Tạo simple robot controller
mkdir -p my_first_robot/my_first_robot
cat > my_first_robot/my_first_robot/robot_controller.py << 'EOF'
#!/usr/bin/env python3

import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Twist
import math
import time

class SimpleRobotController(Node):
    def __init__(self):
        super().__init__('simple_robot_controller')
        
        # Publisher để điều khiển robot
        self.cmd_vel_pub = self.create_publisher(Twist, '/cmd_vel', 10)
        
        # Timer để publish commands
        self.timer = self.create_timer(0.1, self.control_robot)
        
        self.start_time = time.time()
        self.get_logger().info('Simple Robot Controller Started!')
    
    def control_robot(self):
        msg = Twist()
        
        # Simple circular motion
        current_time = time.time() - self.start_time
        
        if current_time < 5.0:  # Move forward for 5 seconds
            msg.linear.x = 0.5
            msg.angular.z = 0.0
        elif current_time < 10.0:  # Turn for 5 seconds  
            msg.linear.x = 0.0
            msg.angular.z = 0.5
        else:  # Stop
            msg.linear.x = 0.0
            msg.angular.z = 0.0
            
        self.cmd_vel_pub.publish(msg)

def main(args=None):
    rclpy.init(args=args)
    controller = SimpleRobotController()
    
    try:
        rclpy.spin(controller)
    except KeyboardInterrupt:
        pass
    
    controller.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
EOF

# Update setup.py
cat > my_first_robot/setup.py << 'EOF'
from setuptools import setup
import os
from glob import glob

package_name = 'my_first_robot'

setup(
    name=package_name,
    version='0.0.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
        (os.path.join('share', package_name, 'launch'), glob('launch/*.launch.py')),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='robot_developer',
    maintainer_email='dev@robot.com',
    description='My first robot simulation package',
    license='Apache License 2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'robot_controller = my_first_robot.robot_controller:main',
        ],
    },
)
EOF

# Build workspace
cd $WORKSPACE_DIR
echo "[INFO] Building workspace..."
colcon build

# Source workspace
source install/setup.bash

echo ""
echo "✅ Robot Simulation Workspace Created!"
echo ""
echo "📁 Workspace structure:"
echo "  $WORKSPACE_DIR/"
echo "  ├── src/"
echo "  │   └── my_first_robot/"
echo "  │       ├── launch/gazebo_sim.launch.py"
echo "  │       └── my_first_robot/robot_controller.py"
echo "  ├── build/"
echo "  ├── install/"
echo "  └── log/"
echo ""
echo "🚀 How to use:"
echo "1. cd $WORKSPACE_DIR"
echo "2. source install/setup.bash"
echo "3. ros2 launch my_first_robot gazebo_sim.launch.py"
echo ""
echo "📖 See the created files for examples and customize as needed!"
