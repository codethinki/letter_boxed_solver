cth_glob_cpp(LBS_SOLVER_SRC "src")
cth_glob_cpp(LBS_SOLVER_INCL "incl")

add_library(lbs_solver STATIC ${LBS_SOLVER_SRC} ${LBS_SOLVER_INCL})
add_library(lbs_solver::solver ALIAS lbs_solver)

cth_target_enable_build_cache(lbs_solver OPTIONAL)


target_include_directories(
        lbs_solver
        PUBLIC incl
)


find_package(cth CONFIG REQUIRED COMPONENTS cth)
target_link_libraries(lbs_solver PUBLIC cth::cth)

# c+2 part (lbs_solver/cp2/cp2.toml): ported files move there one by one.
# lbs_solver links it, so the C++ runner and tests see the ported code
# through its generated headers (<module path>.h, e.g. solver/index.h).
if(LBS_ENABLE_CP2)
    cp2_target(cp2)
    target_link_libraries(lbs_solver PUBLIC lbs_solver_cp2)
    # The not yet ported C++ headers and cth, for legacy cpp { } blocks;
    # the runtime headers for C++ code that includes the generated headers.
    target_include_directories(lbs_solver_cp2 PUBLIC incl)
    target_link_libraries(lbs_solver_cp2 PUBLIC cth::cth cp2::runtime)
endif()

add_subdirectory(runner)

# tests
if(LBS_ENABLE_TESTS)
    add_subdirectory(tests)
endif()