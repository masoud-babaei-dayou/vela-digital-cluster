cmake_minimum_required(VERSION 3.16)

project(velaDigitalCluster LANGUAGES CXX)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup()

set(CMAKE_AUTORCC ON)

qt_add_executable(appvelaDigitalCluster WIN32
    main.cpp
    src.qrc

    src/core/DriveMode.h
    src/core/VehicleState.h
    src/datasource/IVehicleDataSource.h
    src/datasource/DriveSimulator.h
    src/datasource/DriveSimulator.cpp
    src/viewmodel/ClusterViewModel.h
    src/viewmodel/ClusterViewModel.cpp
)

target_link_libraries(appvelaDigitalCluster PRIVATE
    Qt6::Quick
)

add_custom_target(vela_test_sources SOURCES
    tests/tst_drivesimulator.cpp
    tests/tst_clusterviewmodel.cpp
)
