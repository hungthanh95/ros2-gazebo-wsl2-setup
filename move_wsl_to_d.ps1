# Script PowerShell để di chuyển WSL Ubuntu sang ổ D
# Chạy PowerShell với quyền Administrator

param(
    [string]$DistroName = "Ubuntu-22.04",
    [string]$TargetPath = "D:\WSL\Ubuntu22",
    [string]$BackupPath = "D:\WSL\Backup"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "     DI CHUYEN WSL UBUNTU SANG O D" -ForegroundColor Cyan  
Write-Host "========================================" -ForegroundColor Cyan
Write-Host

# Kiểm tra quyền Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "[ERROR] Vui lòng chạy PowerShell với quyền Administrator" -ForegroundColor Red
    Read-Host "Nhấn Enter để thoát"
    exit 1
}

Write-Host "[OK] Đang chạy với quyền Administrator" -ForegroundColor Green
Write-Host

try {
    # Bước 1: Dừng WSL
    Write-Host "Bước 1: Dừng tất cả WSL instances..." -ForegroundColor Yellow
    wsl --shutdown
    Start-Sleep -Seconds 3

    # Bước 2: Kiểm tra distributions
    Write-Host "Bước 2: Kiểm tra WSL distributions..." -ForegroundColor Yellow
    $distributions = wsl --list --quiet
    if ($distributions -notcontains $DistroName) {
        Write-Host "[ERROR] Không tìm thấy distribution: $DistroName" -ForegroundColor Red
        Write-Host "Các distributions có sẵn:" -ForegroundColor Yellow
        wsl --list --verbose
        Read-Host "Nhấn Enter để thoát"
        exit 1
    }

    # Bước 3: Tạo thư mục
    Write-Host "Bước 3: Tạo thư mục..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
    New-Item -ItemType Directory -Path $BackupPath -Force | Out-Null

    # Bước 4: Export
    Write-Host "Bước 4: Export distribution (có thể mất vài phút)..." -ForegroundColor Yellow
    $backupFile = Join-Path $BackupPath "ubuntu-22.04-backup.tar"
    $exportResult = wsl --export $DistroName $backupFile
    
    if ($LASTEXITCODE -ne 0) {
        throw "Không thể export distribution"
    }
    Write-Host "[OK] Export thành công" -ForegroundColor Green

    # Bước 5: Unregister
    Write-Host "Bước 5: Gỡ bỏ distribution cũ..." -ForegroundColor Yellow
    wsl --unregister $DistroName
    Write-Host "[OK] Gỡ bỏ thành công" -ForegroundColor Green

    # Bước 6: Import
    Write-Host "Bước 6: Import vào vị trí mới..." -ForegroundColor Yellow
    $importResult = wsl --import $DistroName $TargetPath $backupFile --version 2
    
    if ($LASTEXITCODE -ne 0) {
        throw "Không thể import distribution"
    }
    Write-Host "[OK] Import thành công" -ForegroundColor Green

    # Bước 7: Set default
    Write-Host "Bước 7: Thiết lập làm distribution mặc định..." -ForegroundColor Yellow
    wsl --set-default $DistroName

    # Bước 8: Kiểm tra kết quả
    Write-Host "Bước 8: Kiểm tra kết quả..." -ForegroundColor Yellow
    wsl --list --verbose

    Write-Host
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "         HOÀN THÀNH DI CHUYỂN" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host
    Write-Host "Ubuntu đã được di chuyển sang: $TargetPath" -ForegroundColor Green
    Write-Host "Backup file tại: $backupFile" -ForegroundColor Green
    Write-Host
    Write-Host "Để kiểm tra, hãy chạy: wsl -d $DistroName" -ForegroundColor Cyan
    Write-Host

    # Tùy chọn xóa backup
    $deleteBackup = Read-Host "Bạn có muốn xóa file backup? (y/n)"
    if ($deleteBackup -eq "y" -or $deleteBackup -eq "Y") {
        Remove-Item $backupFile -Force
        Write-Host "Đã xóa file backup" -ForegroundColor Green
    }

} catch {
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Write-Host
    Write-Host "Đang cố gắng khôi phục..." -ForegroundColor Yellow
    
    if (Test-Path $backupFile) {
        Write-Host "Tìm thấy file backup, đang khôi phục..." -ForegroundColor Yellow
        wsl --import $DistroName $env:LOCALAPPDATA\Packages\CanonicalGroupLimited.Ubuntu22.04LTS_79rhkp1fndgsc\LocalState $backupFile --version 2
    }
    
    Read-Host "Nhấn Enter để thoát"
    exit 1
}

Read-Host "Nhấn Enter để thoát"
