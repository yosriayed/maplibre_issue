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

set(MAPLIBRE_SOURCE_DIR "${CMAKE_BINARY_DIR}/maplibre-native-qt-src")
set(MAPLIBRE_BUILD_DIR "${CMAKE_BINARY_DIR}/maplibre-native-qt-build")
set(MAPLIBRE_INSTALL_DIR "${CMAKE_BINARY_DIR}/maplibre-native-qt-install")

# --- Build MapLibre ---
if(NOT EXISTS "${MAPLIBRE_INSTALL_DIR}/lib/cmake/QMapLibre/QMapLibreConfig.cmake")
    if(NOT EXISTS "${MAPLIBRE_SOURCE_DIR}/.git")
        message(STATUS "Cloning maplibre-native-qt...")
        find_package(Git REQUIRED)
        execute_process(
            COMMAND ${GIT_EXECUTABLE} clone --recurse-submodules --branch main https://github.com/maplibre/maplibre-native-qt.git "${MAPLIBRE_SOURCE_DIR}"
            RESULT_VARIABLE result
        )
        if(NOT result EQUAL 0)
            message(FATAL_ERROR "Failed to clone maplibre-native-qt")
        endif()
    endif()

    message(STATUS "MapLibre not found, building it now...")
    execute_process(
        COMMAND ${CMAKE_COMMAND} --preset ${MAPLIBRE_BUILD_PRESET} -B "${MAPLIBRE_BUILD_DIR}"
        WORKING_DIRECTORY ${MAPLIBRE_SOURCE_DIR}
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to configure MapLibre")
    endif()

    execute_process(
        COMMAND ${CMAKE_COMMAND} --build "${MAPLIBRE_BUILD_DIR}" --config Release
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to build MapLibre (Release)")
    endif()

    execute_process(
        COMMAND ${CMAKE_COMMAND} --install "${MAPLIBRE_BUILD_DIR}" --prefix "${MAPLIBRE_INSTALL_DIR}" --config Release
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to install MapLibre (Release)")
    endif()

    # Also build and install debug for multi-config generators
    execute_process(
        COMMAND ${CMAKE_COMMAND} --build "${MAPLIBRE_BUILD_DIR}" --config Debug
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to build MapLibre (Debug)")
    endif()

    execute_process(
        COMMAND ${CMAKE_COMMAND} --install "${MAPLIBRE_BUILD_DIR}" --prefix "${MAPLIBRE_INSTALL_DIR}" --config Debug
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to install MapLibre (Debug)")
    endif()
else()
    message(STATUS "Found pre-built MapLibre")
endif()


list(APPEND CMAKE_PREFIX_PATH "${MAPLIBRE_INSTALL_DIR}")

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



qmaplibre_location_setup_plugins(app)
