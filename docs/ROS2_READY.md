# ✅ ROS2 Setup Hoàn Thành - Hướng dẫn sử dụng

Chúc mừng! Bạn đã setup thành công ROS2 Humble trên WSL2. 🎉

## 🧪 Test ROS2 cơ bản

### 1. **Test Talker-Listener Demo**

**Terminal 1 - Chạy Talker:**
```bash
wsl -d Ubuntu-22.04
source ~/.bashrc
ros2 run demo_nodes_cpp talker
```

**Terminal 2 - Chạy Listener:**
```bash
wsl -d Ubuntu-22.04
source ~/.bashrc  
ros2 run demo_nodes_py listener
```

### 2. **Các lệnh ROS2 cơ bản**

```bash
# Liệt kê nodes đang chạy
ros2 node list

# Liệt kê topics
ros2 topic list

# Xem thông tin topic
ros2 topic info /chatter

# Echo messages từ topic
ros2 topic echo /chatter

# Liệt kê services
ros2 service list

# Kiểm tra ROS2 domain
echo $ROS_DOMAIN_ID
```

## 🚀 Bắt đầu phát triển với ROS2

### 1. **Navigating Workspace**
```bash
cd ~/ros2_ws
ls -la src/  # Xem các packages
```

### 2. **Build workspace**
```bash
cd ~/ros2_ws
colcon build
source install/setup.bash
```

### 3. **Tạo package mới**

**Python Package:**
```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_python my_robot_package --dependencies rclpy std_msgs geometry_msgs
```

**C++ Package:**
```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_cmake my_robot_cpp --dependencies rclcpp std_msgs geometry_msgs
```

### 4. **Chạy packages đã tạo**
```bash
cd ~/ros2_ws
colcon build --packages-select my_robot_package
source install/setup.bash
# Packages sẽ sẵn sàng để phát triển
```

## 💻 VS Code Development

### 1. **Mở workspace trong VS Code**
```bash
cd ~/ros2_ws
code .
```

### 2. **Extensions đã cài sẵn**
- ROS extension
- C++ IntelliSense  
- Python support
- CMake tools

### 3. **Build tasks có sẵn**
- `Ctrl+Shift+P` → "Tasks: Run Task"
- Chọn "colcon build" để build toàn bộ
- Chọn "colcon build current package" để build package hiện tại

## 📁 Cấu trúc Workspace

```
~/ros2_ws/
├── src/                    # Source packages
│   ├── my_python_package/  # Python demo package
│   └── my_cpp_package/     # C++ demo package
├── build/                  # Build files
├── install/                # Installed packages  
├── log/                    # Build logs
└── .vscode/               # VS Code settings
    ├── settings.json
    ├── tasks.json
    └── c_cpp_properties.json
```

## 🔧 Useful Commands

### Package Management
```bash
# Build specific package
colcon build --packages-select package_name

# Build with debugging
colcon build --cmake-args -DCMAKE_BUILD_TYPE=Debug

# Clean build
rm -rf build install log
colcon build

# Build parallel
colcon build --parallel-workers 4
```

### Development Workflow
```bash
# 1. Edit code
# 2. Build
colcon build --packages-select my_package

# 3. Source
source install/setup.bash

# 4. Run
ros2 run my_package my_node
```

### Debugging
```bash
# Run with debug output
ros2 run my_package my_node --ros-args --log-level debug

# Check node info
ros2 node info /my_node

# Monitor system
ros2 wtf  # What's the failure?
```

## 📚 Next Steps - Học ROS2

### 1. **ROS2 Concepts**
- **Nodes**: Đơn vị thực thi cơ bản
- **Topics**: Giao tiếp async giữa nodes  
- **Services**: Giao tiếp sync request/response
- **Actions**: Giao tiếp long-running tasks
- **Parameters**: Cấu hình động cho nodes

### 2. **Tutorials nên làm**
```bash
# Official ROS2 tutorials
https://docs.ros.org/en/humble/Tutorials.html

# Beginner tutorials:
# - Creating a workspace
# - Creating packages  
# - Writing publisher/subscriber
# - Writing service/client
# - Creating launch files
```

### 3. **Projects Ideas**
- **Robot Simulation**: Turtlesim controller
- **Sensor Processing**: Camera/LiDAR data  
- **Navigation**: Move robot to goal
- **Manipulation**: Robot arm control
- **Computer Vision**: Object detection

## 🛠️ Advanced Setup

### 1. **Add more ROS2 packages**
```bash
sudo apt install ros-humble-navigation2
sudo apt install ros-humble-moveit
sudo apt install ros-humble-gazebo-*
sudo apt install ros-humble-rviz2
```

### 2. **GUI Applications (nếu cần)**
```bash
# Cài đặt X11 server trên Windows (VcXsrv)
# Sau đó:
export DISPLAY=:0
rviz2  # Visualizer
gazebo  # Simulator
```

### 3. **Multiple ROS2 Domains**
```bash
export ROS_DOMAIN_ID=1  # Số từ 0-232
# Cho phép multiple robots/teams
```

## 🔗 Resources

### Documentation
- [ROS2 Humble Docs](https://docs.ros.org/en/humble/)
- [ROS2 Design](https://design.ros2.org/)
- [DDS Concepts](https://docs.ros.org/en/humble/Concepts/About-DDS-Discovery.html)

### Tools
- [Colcon Tutorial](https://colcon.readthedocs.io/)
- [RQT Tools](https://docs.ros.org/en/humble/Concepts/About-RQt.html)
- [Rosbag2](https://docs.ros.org/en/humble/Tutorials/Beginner-CLI-Tools/Recording-And-Playing-Back-Data/Recording-And-Playing-Back-Data.html)

### Community
- [ROS Discourse](https://discourse.ros.org/)
- [ROS Answers](https://answers.ros.org/)
- [GitHub ROS2](https://github.com/ros2)

---

## 🎯 **Bạn đã sẵn sàng phát triển ROS2!** 

Workspace đã được setup hoàn chỉnh với:
- ✅ ROS2 Humble Desktop
- ✅ Development tools (colcon, rosdep, etc.)
- ✅ Sample packages (Python & C++)  
- ✅ VS Code integration
- ✅ Build tasks & IntelliSense

**Happy Robot Programming! 🤖**
