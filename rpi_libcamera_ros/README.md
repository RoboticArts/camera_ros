# rpi-libcamera-tarball-vendor

Build Raspberry Pi `libcamera` **natively** on a Raspberry Pi and package the result as a `.tar.gz` that can later be consumed by a ROS 2 vendor package.

Tested on:
- Raspberry Pi 4
- Ubuntu 24.04 / Raspberry Pi OS-like ARM64 environment
- ROS 2 Jazzy
- `camera_ros` or custom ROS 2 camera packages

`libcamera` uses Meson/Ninja for building, and Raspberry Pi maintains its own fork with Raspberry Pi pipeline/IPA support


## 1. Script installation

Compile and build libcamera for raspberry pi for the latest commit hash:

```bash
cd camera_ros/rpi_libcamera_ros/
rm -rf vendor/rpi-libcamera-*.tar.gz build
./build
```

You can optionally specify a tag, commit hash or branch:

```bash
./build.sh <tag|commit|branch>
```

It creates a tarball in `vendor` folder

## 2. Manual installation

Compile and build libcamera for raspberry pi step by step.

### 1. Install build dependencies

```bash
sudo apt update

sudo apt install -y \
  git \
  build-essential \
  meson \
  ninja-build \
  pkg-config \
  python3-yaml \
  python3-ply \
  python3-jinja2 \
  python3-pip \
  libyaml-dev \
  libudev-dev \
  libdrm-dev \
  libjpeg-dev \
  libtiff-dev \
  libevent-dev \
  libgnutls28-dev \
  libboost-dev \
  libboost-program-options-dev \
  libboost-filesystem-dev \
  libboost-thread-dev \
  libexpat1-dev
```

### 2. Increase swap on Raspberry Pi

Recommended if the Pi freezes during compilation.

```bash
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```


### 3. Clone Raspberry Pi libcamera

```bash
mkdir -p ./build
cd ./build

git clone https://github.com/raspberrypi/libcamera.git
cd libcamera
```

Save the exact commit:

```bash
export LIBCAMERA_COMMIT=$(git rev-parse --short HEAD)
```

### 4. Configure the build

```bash
cd ./build/libcamera

meson setup build \
  --prefix=/opt/rpi-libcamera \
  --buildtype=release \
  -Dpipelines=rpi/vc4 \
  -Dipas=rpi/vc4 \
  -Dv4l2=true \
  -Dgstreamer=disabled \
  -Dtest=false \
  -Ddocumentation=disabled
```

### 5. Compile safely

For Raspberry Pi 4 with low RAM

```
ninja -C build -j2
```

### 6. Install into a staging directory

```bash
rm -rf ./build/stage
mkdir -p ./build/stage

DESTDIR=./build/stage ninja -C build install
```

### 7. Create the tar.gz

```
cd ./build
tar -czvf ./rpi-libcamera-${LIBCAMERA_COMMIT}-arm64.tar.gz stage/opt/rpi-libcamera
```