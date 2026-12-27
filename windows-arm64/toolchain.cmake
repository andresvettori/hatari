# CMake toolchain for Windows ARM64 with llvm-mingw (UCRT). The dependency prefix
# (SDL2, zlib, libpng) comes from the HATARI_DEPS environment variable.
set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_C_COMPILER aarch64-w64-mingw32-clang)
set(CMAKE_CXX_COMPILER aarch64-w64-mingw32-clang++)
set(CMAKE_RC_COMPILER aarch64-w64-mingw32-windres)
if(DEFINED ENV{HATARI_DEPS})
  file(TO_CMAKE_PATH "$ENV{HATARI_DEPS}" _deps)
  set(CMAKE_FIND_ROOT_PATH ${_deps})
  set(CMAKE_PREFIX_PATH ${_deps})
endif()
