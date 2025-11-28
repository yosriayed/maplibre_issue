#!/usr/bin/env bash
set -e


# Get preset from first argument, or guess from OS if not set
PRESET="${1}"

if [[ -z "$PRESET" ]]; then
  # Guess preset from OS
  UNAME_OUT="$(uname -s)"
  case "$UNAME_OUT" in
    Linux*)   PRESET="Linux-OpenGL";;
    Darwin*)  PRESET="macOS";;
    CYGWIN*|MINGW*|MSYS*|Windows_NT) PRESET="Windows-OpenGL";;
    *)        PRESET="Linux-OpenGL";;
  esac
  echo "No preset specified. Guessed preset: $PRESET"
else
  echo "Using preset: $PRESET"
fi

if [[ "$OS" == "Windows_NT" ]]; then
  eval "$(./external/vcvars-bash/vcvarsall.sh x64)"
fi

BUILD_DIR="$PWD/external/maplibre-build/qt6-$PRESET"
INSTALL_DIR="$PWD/external/maplibre-install/qt6-$PRESET"

cd external/maplibre-native-qt

echo "Configuring CMake using preset: $PRESET"

# Warn if QT_ROOT_DIR is not set (recommended for some platforms)
if [[ -z "${QT_ROOT_DIR}" ]]; then
  echo "Warning: QT_ROOT_DIR is not set. Set it to your Qt installation if needed."
fi

echo "configuring..."
cmake --preset "$PRESET" -B "$BUILD_DIR"

echo "building..."

cmake --build "$BUILD_DIR" --config Release -- -j$(nproc)
cmake --build "$BUILD_DIR" --config Debug -- -j$(nproc)

echo "Installing..."

cmake --install "$BUILD_DIR" --prefix $INSTALL_DIR --config Release
cmake --install "$BUILD_DIR" --prefix $INSTALL_DIR --config Debug

echo "✅ Build finished successfully!"


