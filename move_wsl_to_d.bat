@echo off
REM Script di chuyển WSL Ubuntu từ ổ C sang ổ D
REM Chạy script này với quyền Administrator

echo ========================================
echo      DI CHUYEN WSL UBUNTU SANG O D
echo ========================================
echo.

REM Kiểm tra quyền Administrator
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [OK] Đang chạy với quyền Administrator
) else (
    echo [ERROR] Vui lòng chạy script này với quyền Administrator
    pause
    exit /b 1
)

echo.
echo Bước 1: Dừng tất cả WSL instances...
wsl --shutdown

echo.
echo Bước 2: Kiểm tra WSL distributions hiện có...
wsl --list --verbose

echo.
echo Bước 3: Tạo thư mục backup trên ổ D...
mkdir "D:\WSL\Ubuntu22" >nul 2>&1
mkdir "D:\WSL\Backup" >nul 2>&1

echo.
echo Bước 4: Export Ubuntu distribution...
wsl --export Ubuntu-22.04 "D:\WSL\Backup\ubuntu-22.04-backup.tar"

if %errorLevel% neq 0 (
    echo [ERROR] Không thể export Ubuntu distribution
    pause
    exit /b 1
)

echo [OK] Export thành công

echo.
echo Bước 5: Gỡ bỏ Ubuntu distribution cũ...
wsl --unregister Ubuntu-22.04

echo.
echo Bước 6: Import Ubuntu vào vị trí mới trên ổ D...
wsl --import Ubuntu-22.04 "D:\WSL\Ubuntu22" "D:\WSL\Backup\ubuntu-22.04-backup.tar" --version 2

if %errorLevel% neq 0 (
    echo [ERROR] Không thể import Ubuntu distribution
    echo Đang khôi phục từ backup...
    wsl --import Ubuntu-22.04 "%LOCALAPPDATA%\Packages\CanonicalGroupLimited.Ubuntu22.04LTS_79rhkp1fndgsc\LocalState" "D:\WSL\Backup\ubuntu-22.04-backup.tar" --version 2
    pause
    exit /b 1
)

echo [OK] Import thành công

echo.
echo Bước 7: Thiết lập Ubuntu-22.04 làm distribution mặc định...
wsl --set-default Ubuntu-22.04

echo.
echo Bước 8: Kiểm tra kết quả...
wsl --list --verbose

echo.
echo Bước 9: Khởi động Ubuntu và thiết lập user...
echo Bạn sẽ cần tạo user account mới cho Ubuntu
echo.
wsl -d Ubuntu-22.04

echo.
echo ========================================
echo          HOAN THANH DI CHUYEN
echo ========================================
echo.
echo Ubuntu 22.04 đã được di chuyển sang: D:\WSL\Ubuntu22
echo Backup file tại: D:\WSL\Backup\ubuntu-22.04-backup.tar
echo.
echo Để xóa backup file (tuỳ chọn):
echo del "D:\WSL\Backup\ubuntu-22.04-backup.tar"
echo.
pause
