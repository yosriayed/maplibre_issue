set(MAPLIBRE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/external/maplibre-native-qt")
set(MAPLIBRE_BUILD_DIR "${CMAKE_BINARY_DIR}/maplibre-native-qt-build")
set(MAPLIBRE_INSTALL_DIR "${CMAKE_BINARY_DIR}/maplibre-native-qt-install")

# --- Build MapLibre ---
if(NOT EXISTS "${MAPLIBRE_INSTALL_DIR}/lib/cmake/QMapLibre/QMapLibreConfig.cmake")
    if(NOT EXISTS "${MAPLIBRE_SOURCE_DIR}/.git")
        message(FATAL_ERROR "maplibre-native-qt submodule not found or not initialized. Please run 'git submodule update --init --recursive'")
    endif()

    message(STATUS "MapLibre not found, building it now...")
    execute_process(
        COMMAND ${CMAKE_COMMAND}
            -G ${CMAKE_GENERATOR}
            -S ${MAPLIBRE_SOURCE_DIR}
            -B ${MAPLIBRE_BUILD_DIR}
            -D CMAKE_INSTALL_PREFIX=${MAPLIBRE_INSTALL_DIR}
            -D CMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE}
            -D MLN_WITH_OPENGL=ON
        RESULT_VARIABLE result
    )
    if(NOT result EQUAL 0)
        message(FATAL_ERROR "Failed to configure MapLibre")
    endif()

    if(CMAKE_BUILD_TYPE)
        message(STATUS "Building MapLibre for ${CMAKE_BUILD_TYPE} config")
        execute_process(
            COMMAND ${CMAKE_COMMAND} --build "${MAPLIBRE_BUILD_DIR}" --config ${CMAKE_BUILD_TYPE}
            RESULT_VARIABLE result
        )
        if(NOT result EQUAL 0)
            message(FATAL_ERROR "Failed to build MapLibre (${CMAKE_BUILD_TYPE})")
        endif()

        execute_process(
            COMMAND ${CMAKE_COMMAND} --install "${MAPLIBRE_BUILD_DIR}" --prefix "${MAPLIBRE_INSTALL_DIR}" --config ${CMAKE_BUILD_TYPE}
            RESULT_VARIABLE result
        )
        if(NOT result EQUAL 0)
            message(FATAL_ERROR "Failed to install MapLibre (${CMAKE_BUILD_TYPE})")
        endif()
    else()
        message(STATUS "Building MapLibre for Release and Debug configs")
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
    endif()
else()
    message(STATUS "Found pre-built MapLibre")
endif()
