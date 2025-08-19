# Hướng dẫn cài đặt X11 Server cho Gazebo GUI trên Windows

## Tại sao cần X11 Server?

WSL2 không có GUI built-in, nhưng Gazebo cần GUI để hiển thị simulation. X11 server cho phép WSL2 hiển thị ứng dụng GUI trên Windows.

## 🚀 Cài đặt X11 Server

### Phương pháp 1: VcXsrv (Miễn phí - Khuyến nghị)

#### 1. Tải và cài đặt VcXsrv
```
Download: https://sourceforge.net/projects/vcxsrv/
```

#### 2. Cấu hình VcXsrv
1. Khởi động **XLaunch** từ Start Menu
2. **Display settings**: Chọn "Multiple windows"
3. **Client startup**: Chọn "Start no client"  
4. **Extra settings**: 
   - ✅ Tick "Clipboard"
   - ✅ Tick "Primary Selection"
   - ✅ Tick "Native opengl"
   - ✅ Tick **"Disable access control"** (QUAN TRỌNG!)
5. Click **"Save configuration"** và lưu file `.xlaunch`
6. Click **"Finish"**

#### 3. Cấu hình Windows Firewall
VcXsrv sẽ yêu cầu firewall permission:
- ✅ Allow **Private networks**
- ✅ Allow **Public networks** (cho WSL2)

#### 4. Tự động khởi động (Tùy chọn)
- Copy file `.xlaunch` vào thư mục Startup:
  ```
  %APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
  ```

### Phương pháp 2: X410 (Trả phí - Microsoft Store)

#### 1. Cài đặt từ Microsoft Store
```
Search: "X410" trong Microsoft Store
Price: ~$10
```

#### 2. Khởi động X410
- Launch X410 từ Start Menu
- Chọn mode "Windowed Apps"

## 🔧 Cấu hình WSL2

### 1. Cập nhật environment variables
Chạy trong WSL terminal:

```bash
# Thêm vào ~/.bashrc
echo 'export DISPLAY=$(cat /etc/resolv.conf | grep nameserver | awk "{print \$2; exit;}"):0.0' >> ~/.bashrc
echo 'export LIBGL_ALWAYS_INDIRECT=1' >> ~/.bashrc

# Reload bashrc
source ~/.bashrc
```

### 2. Test X11 connection
```bash
# Cài đặt x11-apps để test
sudo apt install x11-apps -y

# Cập nhật DISPLAY với IP chính xác
export DISPLAY=$(ip route list default | awk '{print $3}'):0.0
echo "DISPLAY set to: $DISPLAY"

# Test kết nối
ping -c 1 $(echo $DISPLAY | cut -d: -f1)

# Test với xclock
xclock &

# Test với xeyes  
xeyes &
```

**Lưu ý**: Nếu gặp lỗi "Can't open display", cần:
1. **Kiểm tra VcXsrv đang chạy** trên Windows
2. **Cập nhật DISPLAY**: `export DISPLAY=$(ip route list default | awk '{print $3}'):0.0`
3. **Restart VcXsrv** với "Disable access control" enabled

Nếu thấy cửa sổ clock và eyes xuất hiện trên Windows → X11 hoạt động OK!

## 🤖 Cài đặt và chạy Gazebo

### 1. Chạy script cài đặt Gazebo
```bash
cd /mnt/d/My_Project_2/ros2
chmod +x install_gazebo.sh
./install_gazebo.sh
```

### 2. Test Gazebo
```bash
# Test Gazebo Garden
gz sim &

# Test với ROS2
ros2 launch gazebo_ros gazebo.launch.py
```

### 3. Chạy TurtleBot3 simulation
```bash
cd ~/ros2_ws
./run_turtlebot3_sim.sh
```

## 🐛 Troubleshooting

### Lỗi "cannot connect to X server"

1. **Kiểm tra VcXsrv đang chạy**
   - Tìm icon VcXsrv trong system tray (góc dưới phải)

2. **Kiểm tra DISPLAY variable**
   ```bash
   echo $DISPLAY
   # Phải hiển thị IP:0.0 (VD: 172.20.144.1:0.0)
   ```

3. **Kiểm tra connection**
   ```bash
   # Test ping tới Windows host
   ping $(echo $DISPLAY | cut -d: -f1)
   ```

4. **Reset X11 server**
   - Tắt VcXsrv hoàn toàn
   - Khởi động lại với "Disable access control"

### Lỗi "Authorization required, but no authorization protocol specified"

```bash
# Fix X11 authorization
xhost +local:root
# Hoặc
export XAUTHORITY=$HOME/.Xauthority
```

### Lỗi "libGL error: No matching fbConfigs or visuals found"

```bash
# Sử dụng software rendering
export LIBGL_ALWAYS_INDIRECT=1
export LIBGL_ALWAYS_SOFTWARE=1
```

### Performance issues

1. **Giảm graphics quality**
   ```bash
   # Trong Gazebo, chuyển về wireframe mode
   # View → Wireframe
   ```

2. **Tăng RAM cho WSL2**
   Tạo file `%USERPROFILE%\.wslconfig`:
   ```ini
   [wsl2]
   memory=4GB
   processors=2
   ```

## 🎮 Alternative: Headless Gazebo

Nếu không cần GUI, có thể chạy Gazebo headless:

```bash
# Chạy Gazebo server only (không có GUI)
gz sim -s --headless-rendering -v 4 empty.sdf

# Hoặc với ROS2
ros2 launch gazebo_ros gazebo.launch.py gui:=false
```

## 📱 Remote Access (Advanced)

### VNC Server trong WSL2
```bash
# Cài đặt desktop environment
sudo apt install ubuntu-desktop-minimal -y
sudo apt install tightvncserver -y

# Khởi động VNC
vncserver :1 -geometry 1920x1080 -depth 24

# Connect từ Windows VNC client
# Address: localhost:5901
```

## 🔗 Resources

### Documentation
- [VcXsrv Official](https://sourceforge.net/projects/vcxsrv/)
- [WSL GUI Apps](https://docs.microsoft.com/en-us/windows/wsl/tutorials/gui-apps)
- [Gazebo Documentation](https://gazebosim.org/docs)

### Video Tutorials
- [WSL2 GUI Setup](https://www.youtube.com/results?search_query=wsl2+gui+setup)
- [ROS2 Gazebo Simulation](https://www.youtube.com/results?search_query=ros2+gazebo+simulation)

---

**Lưu ý**: WSL2 với Windows 11 có built-in GUI support (WSLg), nhưng vẫn nên dùng X11 server để ổn định hơn cho Gazebo.
