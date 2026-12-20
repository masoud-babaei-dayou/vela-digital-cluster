cmake_minimum_required(VERSION 3.16)

project(Vela LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Quick Location Positioning)

qt_standard_project_setup()

set(CMAKE_AUTORCC ON)

set(CLIMATE_SOURCES
    backend/ClimateController.h
    backend/ClimateController.cpp
)

qt_add_executable(appVela WIN32
    main.cpp
    ${CLIMATE_SOURCES}
    src.qrc
)

target_link_libraries(appVela PRIVATE
    Qt6::Quick Qt6::Location Qt6::Positioning
)

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 REQUIRED COMPONENTS Test)
    qt_add_executable(tst_window tests/tst_window.cpp src.qrc ${CLIMATE_SOURCES})
    target_link_libraries(tst_window PRIVATE Qt6::Quick Qt6::Test)
    add_test(NAME window COMMAND tst_window -platform offscreen)
endif()
