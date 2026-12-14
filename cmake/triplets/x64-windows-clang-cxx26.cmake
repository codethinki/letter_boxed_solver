# vcpkg triplet: dependencies built with clang-cxx26 and its libc++ (the cp2
# toolchain), like cp2's own triplet. CP2_ROOT: the cp2 install,
# CP2_CLANG_ROOT: the clang-cxx26 install.
set(VCPKG_TARGET_ARCHITECTURE x64)
set(VCPKG_CRT_LINKAGE dynamic)
set(VCPKG_LIBRARY_LINKAGE static)
set(VCPKG_BUILD_TYPE release)
set(VCPKG_ENV_PASSTHROUGH CP2_ROOT CP2_CLANG_ROOT)
set(VCPKG_CHAINLOAD_TOOLCHAIN_FILE "$ENV{CP2_ROOT}/share/cp2/cmake/toolchains/clang-cxx26.cmake")
# Windows SDK tools (rc, mt) and libraries come from the VS environment.
set(VCPKG_LOAD_VCVARS_ENV ON)
# The fork rejects C++-linkage callbacks passed to extern "C" Win32 APIs (gtest does this).
set(VCPKG_CXX_FLAGS "-Wno-function-type-language-linkage")
set(VCPKG_C_FLAGS "")

if(PORT STREQUAL "benchmark")
  # Its feature checks run test programs (try_run), which cannot find the
  # fork's c++.dll inside vcpkg's build environment: answer them up front.
  set(VCPKG_CMAKE_CONFIGURE_OPTIONS "-DHAVE_STD_REGEX=1" "-DHAVE_GNU_POSIX_REGEX=0" "-DHAVE_POSIX_REGEX=0"
    "-DHAVE_STEADY_CLOCK=1" "-DHAVE_PTHREAD_AFFINITY=0")
endif()
