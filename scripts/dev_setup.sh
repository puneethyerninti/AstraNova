#!/usr/bin/env bash
# Installs the packages required to build and package the AstraNova launcher.
set -euo pipefail

if [[ ${EUID} -eq 0 ]]; then
  echo "Run this script as your dev user; it will sudo only when needed."
fi

sudo apt update
sudo apt install -y \
  build-essential \
  ninja-build \
  cmake \
  qt6-base-dev \
  qt6-declarative-dev \
  qt6-tools-dev \
  qml6-module-qtquick-controls \
  qml6-module-qtquick-layouts \
  libsdl2-dev \
  imagemagick \
  mkosi \
  debootstrap \
  git \
  curl \
  pkg-config

echo "Development dependencies installed."
