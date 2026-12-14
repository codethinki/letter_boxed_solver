cmake_minimum_required(VERSION 4.1.1)
project(
  letter-boxed-solver
  LANGUAGES CXX
  VERSION 1.0.0
)

include(cth_setup_utilities)
include(cth_target_utilities)
include(cth_install_utilities)

cth_set_compiler_specifics()
cth_set_latest_c_cpp_standard()
set(CMAKE_CXX_SCAN_FOR_MODULES FALSE)

set(cth_ROOT "${PROJECT_SOURCE_DIR}/lib/cth")

# clang-cxx26 toolchain (cp2 presets): its libc++ is a DLL on Windows; copy it
# next to the programs (cp2_target() does this for c+2 targets).
function(lbs_copy_cxx_runtime target)
	if(WIN32 AND CP2_CLANG_ROOT AND EXISTS "${CP2_CLANG_ROOT}/bin/c++.dll")
		add_custom_command(TARGET ${target} POST_BUILD
			COMMAND "${CMAKE_COMMAND}" -E copy_if_different "${CP2_CLANG_ROOT}/bin/c++.dll" "$<TARGET_FILE_DIR:${target}>"
			VERBATIM)
	endif()
endfunction()

# c+2 (cp2 presets): find_package(cp2) needs CMAKE_PREFIX_PATH=<cp2 install>.
option(LBS_ENABLE_CP2 "Build the c+2 part of the solver (lbs_solver/cp2)" OFF)
if(LBS_ENABLE_CP2)
	find_package(cp2 REQUIRED)
endif()

# test
if(LBS_ENABLE_TESTS)
	message(STATUS "enabled testing")
	enable_testing()
endif()

# subprojects
add_subdirectory(lbs_solver)

# formatting
cth_glob_cpp(
  FORMAT_FILES
  "lbs_solver"
)

#cth_add_uncrustify_target(uncrustify-format OPTIONAL ${FORMAT_FILES})
