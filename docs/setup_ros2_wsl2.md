# Hướng dẫn Setup ROS2 trên WSL2 (Windows)

## 1. Khởi động WSL2
```bash
wsl
```

## 2. Cập nhật hệ thống Ubuntu
```bash
sudo apt update && sudo apt upgrade -y
```

## 3. Cài đặt ROS2 Humble (LTS)

### 3.1. Thiết lập locale
```bash
sudo apt install locales
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
```

### 3.2. Thêm ROS2 repository
```bash
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update && sudo apt install curl -y
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null
```

### 3.3. Cài đặt ROS2
```bash
sudo apt update
sudo apt install ros-humble-desktop -y
```

### 3.4. Cài đặt colcon build tool
```bash
sudo apt install python3-colcon-common-extensions -y
```

### 3.5. Setup environment
```bash
echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

## 4. Cài đặt các dependencies phổ biến

### 4.1. Python dependencies
```bash
sudo apt install python3-pip python3-rosdep python3-rosinstall python3-rosinstall-generator python3-wstool build-essential -y
```

### 4.2. Initialize rosdep
```bash
sudo rosdep init
rosdep update
```

### 4.3. Cài đặt các tools hữu ích
```bash
sudo apt install git vim nano tree htop -y
```

## 5. Tạo ROS2 Workspace

### 5.1. Tạo workspace directory
```bash
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws
```

### 5.2. Build workspace
```bash
colcon build
```

### 5.3. Source workspace
```bash
echo "source ~/ros2_ws/install/setup.bash" >> ~/.bashrc
source ~/.bashrc
```

## 6. Kiểm tra cài đặt

### 6.1. Kiểm tra ROS2 version
```bash
ros2 --version
```

### 6.2. Test với demo nodes
Terminal 1:
```bash
ros2 run demo_nodes_cpp talker
```

Terminal 2:
```bash
ros2 run demo_nodes_py listener
```

## 7. Cài đặt VS Code extensions cho ROS2

Trong VS Code trên Windows, cài đặt các extensions:
- ROS
- Python
- C/C++
- CMake
- Remote - WSL

## 8. Setup VS Code với WSL2

### 8.1. Mở VS Code từ WSL2
```bash
cd ~/ros2_ws
code .
```

### 8.2. Cấu hình VS Code settings
Tạo file `.vscode/settings.json` trong workspace:

```json
{
    "python.defaultInterpreterPath": "/usr/bin/python3",
    "cmake.configureOnOpen": false,
    "ros.distro": "humble",
    "C_Cpp.default.intelliSenseMode": "gcc-x64",
    "C_Cpp.default.compilerPath": "/usr/bin/gcc",
    "C_Cpp.default.cStandard": "c11",
    "C_Cpp.default.cppStandard": "c++14"
}
```

## 9. Tạo package mẫu

### 9.1. Python package
```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_python my_python_package --dependencies rclpy
```

### 9.2. C++ package
```bash
cd ~/ros2_ws/src
ros2 pkg create --build-type ament_cmake my_cpp_package --dependencies rclcpp
```

### 9.3. Build packages
```bash
cd ~/ros2_ws
colcon build
source install/setup.bash
```

## 10. Useful Commands

### Build specific package
```bash
colcon build --packages-select package_name
```

### Clean build
```bash
rm -rf build install log
colcon build
```

### Run with debugging
```bash
ros2 launch package_name launch_file.py --ros-args --log-level debug
```

## Lưu ý quan trọng

1. **File System**: Lưu code trong WSL2 file system (`/home/user/`) thay vì Windows file system để tối ưu performance
2. **GUI Applications**: Cài đặt X11 server (như VcXsrv) nếu cần chạy GUI applications
3. **Network**: WSL2 có network riêng, cần configure port forwarding nếu cần truy cập từ Windows
4. **Memory**: WSL2 sử dụng dynamic memory allocation, có thể cần giới hạn nếu RAM hạn chế

## Troubleshooting

### Lỗi permission denied
```bash
sudo chown -R $USER:$USER ~/ros2_ws
```

### Lỗi colcon command not found
```bash
pip3 install colcon-common-extensions
```

### Lỗi setup.bash not found
```bash
source /opt/ros/humble/setup.bash
```
