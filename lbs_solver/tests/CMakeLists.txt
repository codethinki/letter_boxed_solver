cth_glob_cpp(SOLVER_TESTS_SRC "src")

add_executable(lbs_solver_tests ${SOLVER_TESTS_SRC})
cth_add_resources(lbs_solver_tests "assets/")

cth_target_enable_build_cache(lbs_solver_tests OPTIONAL)
target_include_directories(
        lbs_solver_tests
        PRIVATE src
)


find_package(GTest CONFIG REQUIRED)

target_link_libraries(lbs_solver_tests PRIVATE GTest::gtest_main lbs_solver::solver)
lbs_copy_cxx_runtime(lbs_solver_tests)

# gtest-port.h still uses std::wstring_convert, removed from libc++ in C++26.
target_compile_definitions(lbs_solver_tests PRIVATE
  _LIBCPP_ENABLE_CXX26_REMOVED_WSTRING_CONVERT _LIBCPP_ENABLE_CXX26_REMOVED_CODECVT)

include(GoogleTest)
gtest_discover_tests(lbs_solver_tests)