cmake_minimum_required(VERSION 3.21)
project(MyApp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(NOT DEFINED MAPLIBRE_BUILD_PRESET)
    if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
        set(MAPLIBRE_BUILD_PRESET "Linux-OpenGL")
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Darwin")
        set(MAPLIBRE_BUILD_PRESET "macOS")
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Windows" OR WIN32)
        set(MAPLIBRE_BUILD_PRESET "Windows-OpenGL")
    elseif(CMAKE_SYSTEM_NAME STREQUAL "iOS")
        set(MAPLIBRE_BUILD_PRESET "iOS")
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Android")
        set(MAPLIBRE_BUILD_PRESET "Android-OpenGL")
    elseif(CMAKE_SYSTEM_NAME STREQUAL "Emscripten")
        set(MAPLIBRE_BUILD_PRESET "WASM")
    else()
        set(MAPLIBRE_BUILD_PRESET "Linux-OpenGL")
    endif()
endif()

message(STATUS "Using MAPLIBRE_BUILD_PRESET: ${MAPLIBRE_BUILD_PRESET}")

# --- Qt setup ---
find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Location Positioning)
qt_standard_project_setup(REQUIRES 6.8)

set(MAPLIBRE_INSTALL_DIR "${CMAKE_SOURCE_DIR}/external/maplibre-install/qt6-${MAPLIBRE_BUILD_PRESET}")
list(APPEND CMAKE_PREFIX_PATH "${MAPLIBRE_INSTALL_DIR}")

message(STATUS "Mapblire prefix: ${MAPLIBRE_INSTALL_DIR}")

# Find the package
find_package(QMapLibre COMPONENTS Location REQUIRED)

if(QT_KNOWN_POLICY_QTP0002)
    qt_policy(SET QTP0002 NEW)
endif()

# --- App ---
add_executable(app main.cpp)

qt_add_qml_module(app
    URI MyApp
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(app
    PRIVATE
    Qt::Quick
    QMapLibre::Core
    QMapLibre::Location
)

target_compile_definitions(app PRIVATE MAPLIBRE_INSTALL_DIR="${MAPLIBRE_INSTALL_DIR}")

qmaplibre_location_setup_plugins(app)

if(${CMAKE_SYSTEM_NAME} MATCHES "Windows")
    install(
        IMPORTED_RUNTIME_ARTIFACTS QMapLibre::Core QMapLibre::Location
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
endif()