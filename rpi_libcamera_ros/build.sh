#!/usr/bin/env bash
set -e

BUILD_DIR="$PWD/build"
VENDOR_DIR="$PWD/vendor"
PREFIX="/opt/rpi-libcamera"
JOBS=2
SWAP_SIZE="2G"

echo "== Installing dependencies =="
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

echo "== Enabling swap if missing =="
if ! swapon --show | grep -q "/swapfile"; then
  sudo fallocate -l "$SWAP_SIZE" /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
fi

echo "== Preparing build directory =="
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

if [ ! -d libcamera ]; then
  git clone https://github.com/raspberrypi/libcamera.git
fi

cd libcamera

LIBCAMERA_COMMIT="$(git rev-parse --short HEAD)"
echo "== Building libcamera commit: $LIBCAMERA_COMMIT =="

echo "== Configuring =="
meson setup build \
  --prefix="$PREFIX" \
  --buildtype=release \
  -Dpipelines=rpi/vc4 \
  -Dipas=rpi/vc4 \
  -Dv4l2=true \
  -Dgstreamer=disabled \
  -Dtest=false \
  -Ddocumentation=disabled

echo "== Compiling =="
ninja -C build -j"$JOBS"

echo "== Installing into stage =="
cd "$BUILD_DIR"
rm -rf stage
mkdir -p stage

DESTDIR="$BUILD_DIR/stage" ninja -C "$BUILD_DIR/libcamera/build" install

echo "== Creating tar.gz =="
TARBALL="rpi-libcamera-${LIBCAMERA_COMMIT}-arm64.tar.gz"

tar -czvf "$BUILD_DIR/$TARBALL" -C "$BUILD_DIR/stage" opt/rpi-libcamera

echo "== Moving tarball to vendor =="
mkdir -p "$VENDOR_DIR"

mv "$BUILD_DIR/$TARBALL" "$VENDOR_DIR/"
cp "$VENDOR_DIR/$TARBALL" "$VENDOR_DIR/rpi-libcamera-arm64.tar.gz"

echo "== Done =="
echo "$VENDOR_DIR/$TARBALL"
echo "$VENDOR_DIR/rpi-libcamera-arm64.tar.gz"