# 🖥️ HƯỚNG DẪN CÀI ĐẶT VCXSRV CHO GAZEBO GUI

## 📋 Tổng quan
VcXsrv là X11 server miễn phí cho Windows, cho phép WSL2 hiển thị GUI applications như Gazebo trên màn hình Windows.

---

## 🚀 BƯỚC 1: TẢI VÀ CÀI ĐẶT VCXSRV

### 1.1 Download VcXsrv
- **Link tải**: https://sourceforge.net/projects/vcxsrv/
- **File**: `vcxsrv-64.x.x.x.installer.exe` (phiên bản mới nhất)
- **Kích thước**: ~2MB

### 1.2 Cài đặt VcXsrv
1. Chạy file installer với quyền **Administrator**
2. Chọn **"Full installation"**
3. Để đường dẫn mặc định: `C:\Program Files\VcXsrv\`
4. Click **"Install"**

---

## ⚙️ BƯỚC 2: CẤU HÌNH VCXSRV

### 2.1 Khởi động XLaunch
1. Tìm **"XLaunch"** trong Start Menu
2. Click để mở cửa sổ cấu hình

### 2.2 Display settings (Màn hình 1/4)
```
○ Multiple windows    ✅ (Chọn option này)
○ One large window
○ One window without titlebar
○ Fullscreen

Display number: 0     (Để mặc định)
```

### 2.3 Client startup (Màn hình 2/4)
```
○ Start no client     ✅ (Chọn option này)
○ Start a program
○ XDMCP
```

### 2.4 Extra settings (Màn hình 3/4) - QUAN TRỌNG!
```
✅ Clipboard               (Tick)
✅ Primary Selection        (Tick)
✅ Native opengl            (Tick)
✅ Disable access control   (Tick) ⚠️ QUAN TRỌNG!

Additional parameters for VcXsrv: (để trống)
```

### 2.5 Finish (Màn hình 4/4)
1. Click **"Save configuration"**
2. Lưu file với tên: `gazebo_x11.xlaunch`
3. Chọn vị trí dễ tìm (VD: Desktop)
4. Click **"Finish"**

---

## 🛡️ BƯỚC 3: CẤU HÌNH WINDOWS FIREWALL

### 3.1 Cho phép VcXsrv qua Firewall
Khi VcXsrv khởi động lần đầu, Windows sẽ hỏi:

```
Windows Security Alert
Windows Defender Firewall has blocked some features of this app.

Name: VcXsrv windows X server
Publisher: marha@users.sourceforge.net

✅ Private networks (home, work)     ← Tick
✅ Public networks                   ← Tick (Quan trọng cho WSL2!)

[Allow access]
```

**⚠️ QUAN TRỌNG**: Phải tick cả **Public networks** để WSL2 có thể kết nối!

### 3.2 Kiểm tra Firewall Rules (Tùy chọn)
1. Mở **Windows Defender Firewall**
2. Click **"Allow an app or feature through Windows Defender Firewall"**
3. Tìm **"VcXsrv windows X server"**
4. Đảm bảo cả **Private** và **Public** đều được tick

---

## 🔧 BƯỚC 4: TEST X11 CONNECTION

### 4.1 Khởi động VcXsrv
1. Double-click file `gazebo_x11.xlaunch` đã lưu
2. Hoặc chạy XLaunch và làm theo cấu hình trên
3. **Kiểm tra**: Icon VcXsrv xuất hiện trong System Tray (góc dưới phải)

### 4.2 Test trong WSL2
```bash
cd /mnt/d/My_Project_2/ros2
chmod +x setup_x11.sh
./setup_x11.sh
```

### 4.3 Kết quả mong đợi
- ✅ Cửa sổ **xclock** xuất hiện trên màn hình Windows
- ✅ Đồng hồ hiển thị thời gian hiện tại
- ✅ Có thể di chuyển và resize cửa sổ

---

## 🚀 BƯỚC 5: TEST GAZEBO GUI

### 5.1 Chạy Gazebo với GUI
```bash
cd /mnt/d/My_Project_2/ros2
source /opt/ros/humble/setup.bash
export DISPLAY=$(ip route list default | awk '{print $3}'):0.0

# Test Gazebo GUI
gz sim
```

### 5.2 Kết quả mong đợi
- ✅ Cửa sổ Gazebo mở trên Windows
- ✅ Có thể thấy 3D simulation environment
- ✅ Có thể điều khiển camera và interact với objects

---

## 🔄 TỰ ĐỘNG HÓA (OPTIONAL)

### Auto-start VcXsrv khi boot Windows
1. Copy file `gazebo_x11.xlaunch` 
2. Paste vào thư mục Startup:
   ```
   %APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup
   ```
3. VcXsrv sẽ tự động khởi động khi Windows boot

### Thêm alias trong WSL2
```bash
echo 'alias start-gazebo="export DISPLAY=\$(ip route list default | awk '\''{print \$3}'\''):0.0 && gz sim"' >> ~/.bashrc
source ~/.bashrc

# Sử dụng:
start-gazebo
```

---

## 🐛 TROUBLESHOOTING

### ❌ "Can't open display" error
**Nguyên nhân**: VcXsrv chưa khởi động hoặc firewall block

**Giải pháp**:
1. Kiểm tra VcXsrv icon trong System Tray
2. Restart VcXsrv với "Disable access control"
3. Kiểm tra Windows Firewall settings

### ❌ "Connection refused" error  
**Nguyên nhân**: DISPLAY variable sai hoặc network issue

**Giải pháp**:
```bash
# Check DISPLAY
echo $DISPLAY

# Reset DISPLAY
export DISPLAY=$(ip route list default | awk '{print $3}'):0.0

# Test connectivity
ping -c 1 $(echo $DISPLAY | cut -d: -f1)
```

### ❌ Gazebo chạy chậm hoặc lag
**Giải pháp**:
1. Giảm graphics quality trong Gazebo
2. Close các ứng dụng khác trên Windows
3. Tăng RAM cho WSL2:
   ```ini
   # File: %USERPROFILE%\.wslconfig
   [wsl2]
   memory=4GB
   processors=2
   ```

### ❌ "QStandardPaths: wrong permissions" warning
**Giải pháp**: Warning này không ảnh hưởng, có thể ignore.

---

## 📱 ALTERNATIVE: WINDOWS 11 WSLg

Nếu đang dùng **Windows 11**, có thể thử WSLg (built-in GUI support):

```bash
# Cập nhật WSL2
wsl --update

# Test với WSLg
export DISPLAY=:0
xclock &
```

Tuy nhiên, VcXsrv vẫn ổn định hơn cho Gazebo.

---

## 🎯 SUMMARY

1. **Download & Install** VcXsrv từ SourceForge
2. **Configure XLaunch**: Multiple windows, No client, **Disable access control**
3. **Allow Firewall**: Cả Private và Public networks
4. **Test X11**: `./setup_x11.sh` → thấy xclock
5. **Run Gazebo**: `gz sim` → thấy Gazebo GUI

**Ready for robot simulation!** 🤖🚀
