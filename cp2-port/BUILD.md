# Building with the cp2 toolchain (clang-cxx26 + libc++)

Baseline for porting the solver to c+2: the project is still 100% C++ and builds,
tests and runs with the clang-cxx26 compiler, its libc++ and the cp2 install.

## Requirements

- Windows, a Visual Studio developer shell (Windows SDK, MSVC runtime libraries), CMake ≥ 4.1.1, Ninja.
- `VCPKG_ROOT`: a vcpkg checkout (`lib/cth_cmake/toolchain.cmake` hands off to it).
- `CP2_ROOT`: the cp2 install, here `E:/cs/code/cp2/install` (frozen for the experiment).
- `CP2_CLANG_ROOT`: the clang-cxx26 install, here `E:/cs/code/cpp/compiler/clang-cxx26/build/install`.
- `cp2` on `PATH` (`$CP2_ROOT/bin`).

## Commands

```powershell
$env:CP2_ROOT = "E:/cs/code/cp2/install"
$env:CP2_CLANG_ROOT = "E:/cs/code/cpp/compiler/clang-cxx26/build/install"
$env:PATH = "E:\cs\code\cp2\install\bin;" + $env:PATH

cmake --preset cp2_debug                       # or cp2_release
cmake --build out/build/cp2_debug
ctest --test-dir out/build/cp2_debug --timeout 120
```

Runner with the fixed input of `baseline-output.txt` (first NYT puzzle in `lbs_solver/runner/assets/nyt_puzzles.txt`, `nzatgreibxmc`, as sides `nza tgr eib xmc`):

```powershell
cd out/build/cp2_debug/lbs_solver/runner
"nza`ntgr`neib`nxmc`n`n" | ./lbs_solver_runner.exe
```

The output must equal `cp2-port/baseline-output.txt` (22 solutions); `ctest` must report 5/5 tests passed.

## What the cp2 presets do

- `cp2_debug` / `cp2_release` (`CMakePresets.json`): vcpkg with the triplet `x64-windows-clang-cxx26` from `cmake/triplets/` (dependencies built with the cp2 toolchain file from `$CP2_ROOT`), `CMAKE_PREFIX_PATH=$CP2_ROOT`, `LBS_ENABLE_CP2=ON`.
- `LBS_ENABLE_CP2`: `find_package(cp2)` and the c+2 library `lbs_solver_cp2` (below). The other presets (MSVC, Clang, GCC) are unchanged and leave it off.
- `c++.dll` (the fork's libc++) is copied next to the runner, benchmark and test programs.

## Where ported code goes

- `lbs_solver/cp2/` is a c+2 target (`cp2.toml`: static library `lbs_solver_cp2`); every `*.cp2` / `*.hp2` file in it is transpiled. `placeholder.cp2` only keeps the library non-empty: delete it with the first real file.
- `lbs_solver` (C++) links `lbs_solver_cp2` publicly, so the C++ runner and tests link the ported code and include its generated headers: module `solver.index` → `#include "solver/index.h"`.
- Port file by file: move a header or source of `lbs_solver/incl/solver/` / `lbs_solver/src/solver/` to a module in `lbs_solver/cp2/`, delete the C++ file, switch its includes to the generated header.
- Not yet ported C++ headers are reachable from c+2 through `legacy cpp { #include "solver/settings.hpp" }` (include directory `lbs_solver/incl`); their names are written `@lbs::SIDES` in c+2 code. cth (`<cth/...>`) the same way.

## Changes against master (all needed for the toolchain, none ported)

- `lib/cth/incl/cth/io/log.hpp`: `#include <exception>` (it uses `std::terminate`; MSVC's STL and libstdc++ include it transitively, libc++ does not).
- `lbs_solver/tests/CMakeLists.txt`: `_LIBCPP_ENABLE_CXX26_REMOVED_WSTRING_CONVERT` / `_CODECVT` (gtest 1.15.2 still uses `std::wstring_convert`, removed from libc++ in C++26).
- `cmake/triplets/x64-windows-clang-cxx26.cmake`: `benchmark`'s feature checks run test programs that cannot find `c++.dll` in vcpkg's build environment; they are answered up front.
- `lib/cth_cmake`: submodule moved from `12f2a5c` to `aff38c3` (`origin/main`, the version the local checkout uses).
