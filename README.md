# 🤖 ROS2 + Gazebo Garden Setup for WSL2

Complete automated setup for robot simulation development environment.

## 🚀 Quick Start

### Option 1: Interactive Menu (Recommended)
```bash
cd /mnt/d/My_Project_2/ros2
chmod +x scripts/*.sh
./scripts/menu.sh
```

### Option 2: One-Command Setup
```bash
./scripts/complete_setup.sh
```

### Option 3: Step-by-Step
```bash
./scripts/setup_ros2.sh        # Install ROS2 Humble
./scripts/install_gazebo.sh    # Install Gazebo Garden
./scripts/setup_x11.sh         # Setup X11 for GUI
./scripts/test_complete_setup.sh # Test everything
```

## 📁 Project Structure

```
ros2/
├── README.md                    # This file
├── config.xlaunch              # VcXsrv configuration
├── scripts/                    # All executable scripts
│   ├── menu.sh                 # Interactive menu (START HERE)
│   ├── complete_setup.sh       # Full automated setup
│   ├── setup_ros2.sh          # Install ROS2 Humble
│   ├── install_gazebo.sh      # Install Gazebo Garden
│   ├── setup_x11.sh           # Setup X11 for GUI
│   ├── create_robot_workspace.sh # Create robot workspace
│   └── test_*.sh              # Various testing scripts
├── docs/                       # All documentation
│   ├── FINAL_USAGE_GUIDE.md   # Complete usage guide
│   ├── VCXSRV_SETUP_GUIDE.md  # VcXsrv setup (detailed)
│   ├── GAZEBO_SETUP_COMPLETE.md # Gazebo usage guide
│   └── ...                    # Other guides
└── examples/                   # Example configurations
```

## 🎯 What Gets Installed

- ✅ **ROS2 Humble Desktop** - Complete robot framework
- ✅ **Gazebo Garden 7.9.0** - Modern robot simulator  
- ✅ **ROS2-Gazebo Bridge** - Integration packages
- ✅ **X11 Environment** - GUI support for WSL2
- ✅ **Robot Workspace** - Ready-to-use development environment

## 🔧 Prerequisites

- **Windows 10/11** with WSL2 enabled
- **Ubuntu 22.04** in WSL2
- **VcXsrv X Server** for GUI (auto-download available)

## 📖 Key Documentation

| Document | Description |
|----------|-------------|
| [`docs/FINAL_USAGE_GUIDE.md`](docs/FINAL_USAGE_GUIDE.md) | **Complete usage guide** |
| [`docs/VCXSRV_SETUP_GUIDE.md`](docs/VCXSRV_SETUP_GUIDE.md) | **VcXsrv setup guide** |
| [`docs/GAZEBO_SETUP_COMPLETE.md`](docs/GAZEBO_SETUP_COMPLETE.md) | Gazebo usage guide |

## 🛠️ Main Scripts

| Script | Purpose | Usage |
|--------|---------|-------|
| `scripts/menu.sh` | **Interactive menu** | `./scripts/menu.sh` |
| `scripts/complete_setup.sh` | **Full automated setup** | `./scripts/complete_setup.sh` |
| `scripts/setup_ros2.sh` | Install ROS2 Humble | `./scripts/setup_ros2.sh` |
| `scripts/install_gazebo.sh` | Install Gazebo Garden | `./scripts/install_gazebo.sh` |

## 🚨 Troubleshooting

### GUI not working?
```bash
./scripts/setup_x11.sh
# Then install VcXsrv on Windows (see docs/VCXSRV_SETUP_GUIDE.md)
```

### Need help?
```bash
./scripts/menu.sh  # Interactive help system
```

## 🎊 Success Verification

After setup, you should be able to:
- ✅ Run `ros2 --help` 
- ✅ Run `gz sim` (with VcXsrv)
- ✅ See `ros_gz_bridge` in `ros2 pkg list`
- ✅ Create and build robot packages

## 📞 Quick Commands

```bash
# Start interactive menu
cd /mnt/d/My_Project_2/ros2 && ./scripts/menu.sh

# Test Gazebo GUI  
./scripts/test_gazebo_gui.sh

# Create robot workspace
./scripts/create_robot_workspace.sh

# Check system status
./scripts/test_complete_setup.sh
```

---

**🎯 Ready for robot simulation development!** 🤖🚀

*Complete setup for ROS2 Humble + Gazebo Garden on WSL2*
