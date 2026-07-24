cmake_minimum_required(VERSION 3.22.1)
project(cam2ext LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_compile_options(
  -Os
  -Wall
  -Wno-unused-parameter
  -fvisibility=hidden
  -fvisibility-inlines-hidden
  -ffunction-sections
  -fdata-sections
  -fno-exceptions
  -fno-rtti
)
add_link_options(
  -Wl,--gc-sections
  -Wl,--strip-all
  -Wl,--exclude-libs,ALL
)

add_library(cam2ext SHARED main.cpp companion.cpp)
target_link_libraries(cam2ext log)

add_executable(envctl envctl.c)
target_compile_options(envctl PRIVATE -fPIE)
target_link_options(envctl PRIVATE -pie)
