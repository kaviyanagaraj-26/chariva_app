cmake_minimum_required(VERSION 3.16)
project(chariva_backend LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(SQLite3 REQUIRED)

add_executable(chariva_server chariva_server.cpp)
target_link_libraries(chariva_server PRIVATE SQLite::SQLite3 ws2_32)
