cmake_minimum_required(VERSION 3.16)

project(Vela LANGUAGES CXX)

find_package(Qt6 6.9 REQUIRED COMPONENTS Quick Quick3D Location Positioning ShaderTools Multimedia)

qt_standard_project_setup()

set(CMAKE_AUTORCC ON)
qt_add_big_resources(VEHICLE_ASSETS vehicle.qrc)
qt_add_big_resources(MUSIC_ASSETS music.qrc)

# Reuse the local map geometry on both GPU and software renderers.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS assets/images/frankfurt.svg)
file(READ assets/images/frankfurt.svg day_map)
string(REPLACE "#152437" "#e7edf2" day_map "${day_map}")
string(REPLACE "#1c4963" "#83beda" day_map "${day_map}")
string(REPLACE "#0c2944" "#a4dbf5" day_map "${day_map}")
string(REPLACE "#174143" "#bce4c5" day_map "${day_map}")
string(REPLACE "#21364e" "#d1dce5" day_map "${day_map}")
string(REPLACE "#283d54" "#bccbd7" day_map "${day_map}")
string(REPLACE "#40556b" "#ffffff" day_map "${day_map}")
string(REPLACE "#50667e" "#acbfce" day_map "${day_map}")
string(REPLACE "#2d4056" "#ffffff" day_map "${day_map}")
set(day_svg "${CMAKE_CURRENT_BINARY_DIR}/frankfurt-day.svg")
file(GENERATE OUTPUT "${day_svg}" CONTENT "${day_map}")
set_source_files_properties("${day_svg}" PROPERTIES QT_RESOURCE_ALIAS frankfurt-day.svg)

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
qt_add_resources(appVela day_map PREFIX "/assets/images" FILES "${day_svg}")

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 REQUIRED COMPONENTS Test)
    qt_add_executable(tst_window tests/tst_window.cpp src.qrc ${BACKEND_SOURCES} ${VEHICLE_ASSETS} ${MUSIC_ASSETS})
    target_link_libraries(tst_window PRIVATE Qt6::Quick Qt6::Quick3D Qt6::Test Qt6::Multimedia)
    qt_add_shaders(tst_window test_map_style PREFIX "/" FILES shaders/night-map.frag)
    qt_add_resources(tst_window test_day_map PREFIX "/assets/images" FILES "${day_svg}")
    add_test(NAME window COMMAND tst_window -platform offscreen)
endif()
