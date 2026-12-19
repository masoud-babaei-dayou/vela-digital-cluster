cmake_minimum_required(VERSION 3.16)

project(Vela LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup()

set(CMAKE_AUTORCC ON)

qt_add_executable(appVela WIN32
    main.cpp
    src.qrc
)

target_link_libraries(appVela PRIVATE
    Qt6::Quick
)

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 REQUIRED COMPONENTS Test)
    qt_add_executable(tst_window tests/tst_window.cpp src.qrc)
    target_link_libraries(tst_window PRIVATE Qt6::Quick Qt6::Test)
    add_test(NAME window COMMAND tst_window -platform offscreen)
endif()
