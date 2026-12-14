#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y curl unzip xz-utils zip libglu1-mesa

FLUTTER_ROOT="${HOME}/flutter"
ANDROID_SDK_ROOT="${HOME}/Android/Sdk"
ANDROID_CMDLINE_TOOLS="${ANDROID_SDK_ROOT}/cmdline-tools/latest"

if [[ ! -x "${FLUTTER_ROOT}/bin/flutter" ]]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "${FLUTTER_ROOT}"
fi

if [[ ! -x "${ANDROID_CMDLINE_TOOLS}/bin/sdkmanager" ]]; then
  archive="$(mktemp)"
  tools_dir="$(mktemp -d)"
  cleanup() {
    rm -f "${archive}"
    rmdir "${tools_dir}" 2>/dev/null || true
  }
  trap cleanup EXIT
  curl --fail --location --retry 3 \
    https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip \
    --output "${archive}"
  unzip -q "${archive}" -d "${tools_dir}"
  mkdir -p "${ANDROID_SDK_ROOT}/cmdline-tools"
  mv "${tools_dir}/cmdline-tools" "${ANDROID_CMDLINE_TOOLS}"
fi

export ANDROID_HOME="${ANDROID_SDK_ROOT}"
export ANDROID_SDK_ROOT
export PATH="${FLUTTER_ROOT}/bin:${ANDROID_CMDLINE_TOOLS}/bin:${ANDROID_SDK_ROOT}/platform-tools:${PATH}"

for _ in $(seq 1 50); do
  printf 'y\n'
done | sdkmanager --sdk_root="${ANDROID_SDK_ROOT}" --licenses

sdkmanager --sdk_root="${ANDROID_SDK_ROOT}" \
  "platform-tools" \
  "platforms;android-36" \
  "build-tools;36.0.0"

flutter config --no-analytics --android-sdk "${ANDROID_SDK_ROOT}"
flutter precache --android

if [[ ! -d android ]]; then
  flutter create --platforms=android --project-name cyber_range_trainer .
fi

flutter pub get
