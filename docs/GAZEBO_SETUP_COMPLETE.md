# Gazebo Garden với ROS2 Humble - Hướng dẫn sử dụng

## ✅ Đã cài đặt thành công

### Các package đã cài đặt:
- **Gazebo Garden** 7.9.0 - Simulator chính
- **ROS2-Gazebo Bridge packages**:
  - `ros_gz_bridge` - Cầu nối giữa ROS2 và Gazebo
  - `ros_gz_interfaces` - Interface messages cho communication
  - `ros_gz_sim` - ROS2 integration với Gazebo Sim

## 🖥️ Thiết lập X11 Server cho GUI (Windows)

### Bước 1: Cài đặt VcXsrv X Server
1. Tải và cài đặt VcXsrv từ: https://sourceforge.net/projects/vcxsrv/
2. Khởi động XLaunch với cấu hình:
   - Display number: 0
   - Start no client: ✓
   - Clipboard: ✓ 
   - Primary Selection: ✓
   - Native opengl: ✓
   - **Disable access control: ✓** (Quan trọng!)

### Bước 2: Cấu hình WSL2
```bash
# Thêm vào ~/.bashrc trong WSL
export DISPLAY=$(cat /etc/resolv.conf | grep nameserver | awk '{print $2}'):0.0
export LIBGL_ALWAYS_INDIRECT=1
```

## 🚀 Test Gazebo

### 1. Test cơ bản (không GUI)
```bash
wsl -d Ubuntu-22.04 -e bash -c "cd /mnt/d/My_Project_2/ros2 && source /opt/ros/humble/setup.bash && gz sim --version"
```

### 2. Test với GUI (cần X11 server)
```bash
wsl -d Ubuntu-22.04 -e bash -c "cd /mnt/d/My_Project_2/ros2 && source /opt/ros/humble/setup.bash && gz sim"
```

### 3. Test với world có sẵn
```bash
wsl -d Ubuntu-22.04 -e bash -c "cd /mnt/d/My_Project_2/ros2 && source /opt/ros/humble/setup.bash && gz sim empty.sdf"
```

## 🤖 Test ROS2-Gazebo Integration

### 1. Chạy Gazebo với ROS2 bridge
Terminal 1:
```bash
cd /mnt/d/My_Project_2/ros2
source /opt/ros/humble/setup.bash
gz sim empty.sdf
```

Terminal 2:
```bash
cd /mnt/d/My_Project_2/ros2  
source /opt/ros/humble/setup.bash
ros2 run ros_gz_bridge parameter_bridge
```

### 2. Kiểm tra topics
```bash
source /opt/ros/humble/setup.bash
ros2 topic list
```

## 🛠️ Tạo workspace robot mới

### 1. Tạo workspace
```bash
cd /mnt/d/My_Project_2/ros2
mkdir -p robot_simulation_ws/src
cd robot_simulation_ws
colcon build
source install/setup.bash
```

### 2. Tạo package robot đơn giản
```bash
cd src
ros2 pkg create --build-type ament_python my_robot_sim --dependencies rclpy ros_gz_bridge ros_gz_sim
```

## 📝 Các lệnh hữu ích

### Gazebo commands:
- `gz sim --help` - Xem help
- `gz model list` - Liệt kê models
- `gz topic list` - Liệt kê Gazebo topics
- `gz service list` - Liệt kê Gazebo services

### ROS2-Gazebo bridge:
- `ros2 run ros_gz_bridge parameter_bridge --help` - Help cho bridge
- `ros2 topic echo /clock` - Xem simulation time
- `ros2 topic list | grep gz` - Xem Gazebo topics trong ROS2

## 🔧 Troubleshooting

### Nếu Gazebo không hiển thị GUI:
1. Kiểm tra VcXsrv có đang chạy không
2. Kiểm tra Windows Firewall có block VcXsrv không
3. Thử: `export DISPLAY=:0.0` trong WSL

### Nếu ROS2 bridge không hoạt động:
1. Kiểm tra cả Gazebo và ROS2 đều được source
2. Khởi động lại both terminals
3. Kiểm tra `gz topic list` và `ros2 topic list`

## 🎯 Bước tiếp theo
1. Thiết lập X11 server theo hướng dẫn trên
2. Test Gazebo GUI
3. Tạo robot model đầu tiên
4. Thực hành simulation cơ bản
