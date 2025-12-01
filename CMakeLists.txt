cmake_minimum_required(VERSION 3.21)
project(MyApp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)



# --- Qt setup ---
find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Location Positioning)
qt_standard_project_setup(REQUIRES 6.8)

include(cmake/maplibre.cmake)

list(APPEND CMAKE_PREFIX_PATH "${MAPLIBRE_INSTALL_DIR}")
set(QML_IMPORT_PATH "${MAPLIBRE_INSTALL_DIR}/qml")
set(QT_PLUGIN_PATH "${MAPLIBRE_INSTALL_DIR}/plugins")

# Find the package
find_package(QMapLibre COMPONENTS Location REQUIRED)

if(QT_KNOWN_POLICY_QTP0002)
    qt_policy(SET QTP0002 NEW)
endif()

# --- App ---
qt_add_executable(app main.cpp)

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
