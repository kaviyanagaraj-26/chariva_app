cmake_minimum_required(VERSION 3.16)
project(chariva_core LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(chariva_core SHARED chariva_core.cpp)
target_include_directories(chariva_core PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

add_executable(chariva_cli chariva_cli.cpp)
target_link_libraries(chariva_cli PRIVATE chariva_core)
