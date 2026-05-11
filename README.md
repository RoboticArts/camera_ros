# camera_ros + raspberrypi/libcamera

This repository contains a fork/adaptation of `camera_ros` designed to work with Raspberry Pi CSI cameras on Ubuntu 24.04 + ROS 2 Jazzy.

The main issue is that Raspberry Pi CSI cameras depend on Raspberry Pi's custom `libcamera` stack and IPA/pipeline implementation, which is not always fully compatible with the default Ubuntu packages.

The usual workaround is compiling `raspberrypi/libcamera` from source, but this is slow and inconvenient on Raspberry Pi devices.

This repository solves that by providing:

- Precompiled `raspberrypi/libcamera` automatically installed through `rpi_libcamera_ros`
- Script to generate/update the `raspberrypi/libcamera` vendor tarball
- Automatic detection of Raspberry Pi ARM64 environments inside `camera_ros`

See each [rpi_libcamera_ros/README.md](rpi_libcamera_ros/README.md) and [camera_ros/README.md](camera_ros/README.md) for more information:

```bash
camera_ros/
├── camera_ros/          # ROS2 camera node
└── rpi_libcamera_ros/   # Raspberry Pi libcamera vendor package
```

## Usage

Use it like a standard ROS 2 package.

- On non-ARM64 platforms, it uses the system libcamera.
- On ARM64 devices (such as Raspberry Pi), it automatically uses the raspberrypi/libcamera fork.

1. Clone the repository

```
mkdir -p ~/camera_ws/src
cd ~/camera_ws/src
git clone https://github.com/RoboticArts/camera_ros.git
```

2. (Optional) Build your own `raspberrypi/libcamera` bundle if you need a newer version than the provided tarball in `rpi_libcamera_ros/vendor` folder.

```
cd camera_ros/rpi_libcamera_ros/
rm -rf vendor/rpi-libcamera-*.tar.gz build
./build
```

3. Install dependencies and build

```
cd ~/camera_ws
rosdep update && rosdep install --from-paths src --ignore-src -y -r --rosdistro jazzy
colcon build --symlink-install
source install/setup.bash
```

4. Launch the camera node

```
ros2 launch camera_ros camera.launch.py
```
