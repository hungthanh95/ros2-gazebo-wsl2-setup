# Hướng dẫn di chuyển WSL Ubuntu sang ổ D

## Tại sao cần di chuyển WSL sang ổ D?

1. **Tiết kiệm dung lượng ổ C**: WSL có thể chiếm nhiều GB trên ổ hệ thống
2. **Hiệu suất tốt hơn**: Ổ D thường có nhiều dung lượng trống hơn
3. **Quản lý dễ dàng**: Dễ backup và quản lý files
4. **Tránh conflict**: Tránh xung đột với Windows system files

## 📋 Điều kiện tiên quyết

- Windows 10/11 với WSL2 đã cài đặt
- Quyền Administrator
- Ít nhất 5GB dung lượng trống trên ổ D
- Ubuntu WSL đã được cài đặt

## 🔧 Phương pháp 1: Sử dụng Script PowerShell (Khuyến nghị)

### Bước 1: Mở PowerShell với quyền Administrator
```powershell
# Nhấn Win + X, chọn "Windows PowerShell (Admin)"
# Hoặc tìm PowerShell trong Start Menu, click chuột phải, chọn "Run as administrator"
```

### Bước 2: Cho phép chạy scripts (nếu cần)
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Bước 3: Chạy script di chuyển
```powershell
cd "D:\My_Project_2\ros2"
.\move_wsl_to_d.ps1
```

### Bước 4: Theo dõi quá trình
Script sẽ:
1. ✅ Dừng tất cả WSL instances
2. ✅ Tạo thư mục đích trên ổ D
3. ✅ Export Ubuntu distribution hiện tại
4. ✅ Gỡ bỏ installation cũ
5. ✅ Import vào vị trí mới
6. ✅ Thiết lập làm distribution mặc định

## 🔧 Phương pháp 2: Sử dụng Script Batch

### Bước 1: Mở Command Prompt với quyền Administrator
```cmd
# Nhấn Win + R, gõ "cmd", nhấn Ctrl + Shift + Enter
```

### Bước 2: Chạy script
```cmd
cd "D:\My_Project_2\ros2"
move_wsl_to_d.bat
```

## 🔧 Phương pháp 3: Manual (Advanced Users)

### Bước 1: Dừng WSL
```cmd
wsl --shutdown
```

### Bước 2: Tạo thư mục đích
```cmd
mkdir "D:\WSL\Ubuntu22"
mkdir "D:\WSL\Backup"
```

### Bước 3: Export distribution
```cmd
wsl --export Ubuntu-22.04 "D:\WSL\Backup\ubuntu-backup.tar"
```

### Bước 4: Unregister distribution cũ
```cmd
wsl --unregister Ubuntu-22.04
```

### Bước 5: Import vào vị trí mới
```cmd
wsl --import Ubuntu-22.04 "D:\WSL\Ubuntu22" "D:\WSL\Backup\ubuntu-backup.tar" --version 2
```

### Bước 6: Thiết lập default
```cmd
wsl --set-default Ubuntu-22.04
```

## ✅ Kiểm tra kết quả

### Kiểm tra vị trí WSL
```cmd
wsl --list --verbose
```

### Kiểm tra dung lượng
```cmd
# Trước khi di chuyển (ổ C)
dir "%LOCALAPPDATA%\Packages\CanonicalGroupLimited.Ubuntu*" /s

# Sau khi di chuyển (ổ D)  
dir "D:\WSL\Ubuntu22" /s
```

### Test khởi động WSL
```cmd
wsl -d Ubuntu-22.04
```

## 🚨 Troubleshooting

### Lỗi "Access denied"
- Đảm bảo chạy với quyền Administrator
- Tắt antivirus tạm thời
- Kiểm tra Windows Defender exceptions

### Lỗi "The system cannot find the specified file"
```cmd
# Kiểm tra distribution có tồn tại không
wsl --list --all

# Kiểm tra đường dẫn
wsl --list --verbose
```

### Lỗi "WSL 2 requires an update to its kernel component"
```cmd
# Tải và cài đặt WSL2 kernel update
# https://aka.ms/wsl2kernel
```

### Lỗi "The requested operation could not be completed due to a virtual disk system limitation"
- Đảm bảo ổ D có đủ dung lượng trống (ít nhất 5GB)
- Kiểm tra ổ D không bị write-protected

### Khôi phục nếu có lỗi
```cmd
# Nếu có file backup
wsl --import Ubuntu-22.04 "C:\WSL\Ubuntu22" "D:\WSL\Backup\ubuntu-backup.tar" --version 2

# Hoặc cài đặt lại từ đầu
wsl --install Ubuntu-22.04
```

## 📊 So sánh trước và sau di chuyển

| Thuộc tính | Trước (ổ C) | Sau (ổ D) |
|------------|-------------|-----------|
| Vị trí | `%LOCALAPPDATA%\Packages\...` | `D:\WSL\Ubuntu22` |
| Dung lượng ổ C | Giảm 2-5GB | Tăng |
| Dung lượng ổ D | Không đổi | Giảm 2-5GB |
| Hiệu suất | Có thể chậm | Tốt hơn |
| Backup | Khó | Dễ dàng |

## 💡 Tips và Best Practices

### 1. Backup trước khi di chuyển
```cmd
wsl --export Ubuntu-22.04 "D:\WSL\Backup\ubuntu-full-backup.tar"
```

### 2. Thiết lập WSL configuration
Tạo file `.wslconfig` trong `%USERPROFILE%`:
```ini
[wsl2]
memory=4GB
processors=2
swap=2GB
swapFile=D:\\WSL\\swap.vhdx
```

### 3. Optimize performance
```bash
# Trong WSL Ubuntu
sudo apt update && sudo apt upgrade -y
sudo apt autoremove -y
sudo apt autoclean
```

### 4. Regular maintenance
```cmd
# Compact VHDX file (nén lại)
wsl --shutdown
diskpart
# select vdisk file="D:\WSL\Ubuntu22\ext4.vhdx"
# compact vdisk
# exit
```

## 🔗 Tài liệu tham khảo

- [WSL Documentation](https://docs.microsoft.com/en-us/windows/wsl/)
- [WSL2 Installation Guide](https://docs.microsoft.com/en-us/windows/wsl/install)
- [WSL Best Practices](https://docs.microsoft.com/en-us/windows/wsl/setup/environment)

---

**Lưu ý**: Quá trình di chuyển có thể mất 10-30 phút tùy thuộc vào kích thước distribution và tốc độ ổ cứng.
