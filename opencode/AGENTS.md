# C++ projects

- Configure with CMake and `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` so clangd sees the real compile flags.
- Build with `cmake --build build` and run tests with `ctest --test-dir build` before calling a task done.
- Follow the project's .clang-format. Format only the files you changed.
