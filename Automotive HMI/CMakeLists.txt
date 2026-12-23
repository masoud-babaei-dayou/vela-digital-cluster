cmake_minimum_required(VERSION 3.16)

project(Vela LANGUAGES CXX)

find_package(Qt6 6.9 REQUIRED COMPONENTS Quick Quick3D Location Positioning ShaderTools Multimedia)

qt_standard_project_setup()

set(CMAKE_AUTORCC ON)
qt_add_big_resources(VEHICLE_ASSETS vehicle.qrc)
qt_add_big_resources(MUSIC_ASSETS music.qrc)

set(BACKEND_SOURCES
    backend/ClimateController.h
    backend/ClimateController.cpp
    backend/MusicController.h
    backend/MusicController.cpp
)

qt_add_executable(appVela WIN32
    main.cpp
    ${BACKEND_SOURCES}
    ${MUSIC_ASSETS}
    ${VEHICLE_ASSETS}
    src.qrc
)

target_link_libraries(appVela PRIVATE
    Qt6::Quick Qt6::Quick3D Qt6::Location Qt6::Positioning Qt6::Multimedia
)
qt_add_shaders(appVela map_style PREFIX "/" FILES shaders/night-map.frag)

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 REQUIRED COMPONENTS Test)
    qt_add_executable(tst_window tests/tst_window.cpp src.qrc ${BACKEND_SOURCES} ${VEHICLE_ASSETS} ${MUSIC_ASSETS})
    target_link_libraries(tst_window PRIVATE Qt6::Quick Qt6::Quick3D Qt6::Test Qt6::Multimedia)
    qt_add_shaders(tst_window test_map_style PREFIX "/" FILES shaders/night-map.frag)
    add_test(NAME window COMMAND tst_window -platform offscreen)
endif()
