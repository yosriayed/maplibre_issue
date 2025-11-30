# Project Overview

This project is a C++/Qt QML application that demonstrates the integration of MapLibre GL Native for map rendering. It utilizes the `QMapLibre` library, which provides a Qt-friendly interface to MapLibre GL Native. The application displays an interactive map, allowing for features like setting map styles, center coordinates, zoom levels, and adding custom sources and layers.

## Technologies Used

*   **C++:** Core application logic.
*   **Qt 6:** Application framework, including Qt Quick for UI, Qt Location, and Qt Positioning.
*   **QML:** Declarative UI language for building the application's user interface.
*   **MapLibre GL Native:** High-performance, cross-platform vector tile rendering library.
*   **QMapLibre:** A Qt wrapper for MapLibre GL Native, providing seamless integration.
*   **CMake:** Build system for managing the project and its dependencies.

## Project Structure

*   `.`: Main application files (`main.cpp`, `Main.qml`, `CMakeLists.txt`).
*   `external/maplibre-native-qt`: Git submodule containing the `maplibre-native-qt` library.
*   `external/maplibre-build`: Directory where `maplibre-native-qt` is built.
*   `external/maplibre-install`: Directory where `maplibre-native-qt` is installed.
*   `build_maplibre.sh`: Script to build and install the `maplibre-native-qt` dependency.

## Building and Running

This project requires `maplibre-native-qt` to be built and installed locally first. The `build_maplibre.sh` script automates this process.

### 1. Build MapLibre Native for Qt

Navigate to the project root and run the `build_maplibre.sh` script. You can optionally provide a preset (e.g., `Windows-OpenGL`, `Linux-OpenGL`, `macOS`) or let the script guess based on your operating system.

```bash
# Example for Windows
QT_ROOT_DIR="/C/Qt/6.10.0/msvc2019_64" ./build_maplibre.sh Windows-OpenGL

# Example for Linux (script will guess if no preset is given)
./build_maplibre.sh
```

**Note:** If `QT_ROOT_DIR` is not set, the script might issue a warning. Ensure it points to your Qt installation directory if necessary. For Windows, `vcvarsall.sh` is used to set up the Visual Studio environment.

### 2. Build the Application

After `maplibre-native-qt` is built and installed, you can build the main application using CMake.

```bash
# Create a build directory
mkdir build
cd build

# Configure CMake. The MAPLIBRE_INSTALL_DIR is automatically set based on the build_maplibre.sh output.
# Adjust the generator (-G) as needed for your environment (e.g., "Ninja", "Visual Studio 17 2022")
cmake .. -G "Ninja"

# Build the application
cmake --build . --config Release
```

### 3. Run the Application

The executable will be located in your build directory (e.g., `build/Release/app.exe` on Windows).

```bash
# From the build directory
./app # Or app.exe on Windows
```

## Application Details

*   **`main.cpp`**: The entry point of the application. It sets up the MapLibre runtime by configuring `QML_IMPORT_PATH` and `QT_PLUGIN_PATH` to ensure the QML engine can find the `QMapLibre` modules and plugins. It then initializes a `QQmlApplicationEngine` and loads `Main.qml`. Debug logging for `qt.location`, `qt.positioning`, and `maplibre` categories is enabled.
*   **`Main.qml`**: Defines the user interface. It creates a `Window` containing a `MapView` component from `MapLibre.Location`. It demonstrates how to:
    *   Set the map plugin to "maplibre".
    *   Specify a style URL (e.g., `https://demotiles.maplibre.org/style.json`).
    *   Set the initial center coordinate and zoom level.
    *   Add a custom image source and raster layer to the map (e.g., a radar image overlay).
    *   Includes a shortcut (`F` key) to toggle between full-window map view and a smaller view.
*   **`CMakeLists.txt`**: Configures the CMake build for the main application. It finds Qt6 components and `QMapLibre`. It sets the `MAPLIBRE_INSTALL_DIR` to point to the local installation of `maplibre-native-qt`, which is then used as `CMAKE_PREFIX_PATH` for `find_package(QMapLibre)`.

## Development Conventions

*   **C++ Standard:** C++20.
*   **Logging:** Verbose logging for `qt.location`, `qt.positioning`, and `maplibre` is enabled in `main.cpp`.
*   **Code Style:** Refer to the `.clang-format` and `.clang-tidy` files within `external/maplibre-native-qt` for code formatting and static analysis guidelines, which are likely followed in this project as well.
