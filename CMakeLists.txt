# CMake 最低版本要求
cmake_minimum_required(VERSION 3.10)

# 项目名称
project(MyCPPProject)

# ----------------------------------------------------
# C++ 标准和编译器设置
# ----------------------------------------------------
# 设置 C++ 标准为 C++11
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ----------------------------------------------------
# Oracle OCI 库的查找和配置
# ----------------------------------------------------
set(ORACLE_INCLUDE_DIR /usr/include/oracle/21/client64)
set(ORACLE_LIBRARY_DIR /usr/lib/oracle/21/client64/lib)

find_library(OCI_LIBRARY NAMES clntsh PATHS ${ORACLE_LIBRARY_DIR} REQUIRED)
find_library(OCCI_LIBRARY NAMES occi PATHS ${ORACLE_LIBRARY_DIR} REQUIRED)
find_library(OCI_CORE_LIBRARY NAMES clntshcore PATHS ${ORACLE_LIBRARY_DIR} REQUIRED)

# ----------------------------------------------------
# 定义要编译的可执行文件
# ----------------------------------------------------
add_executable(test_g++ test_g++.cpp)
add_executable(test_oracle test_oracle.cpp)

# ----------------------------------------------------
# C++ ABI 兼容性修复 (关键!)
# ----------------------------------------------------
# Oracle OCCI 库是用旧的 C++ ABI 编译的。
# 这个定义强制 test_oracle 程序也使用旧的 ABI，从而解决了
# 与 std::string 相关的 "undefined reference" 链接错误。
target_compile_definitions(test_oracle
    PRIVATE
    _GLIBCXX_USE_CXX11_ABI=0
)

# ----------------------------------------------------
# 链接库
# ----------------------------------------------------
# 将 Oracle 头文件目录添加到 test_oracle 的 include 路径中
target_include_directories(test_oracle
    PRIVATE
    ${ORACLE_INCLUDE_DIR}
)

# 为 test_oracle 可执行文件链接所有必需的 Oracle 库
target_link_libraries(test_oracle
    PRIVATE
    ${OCCI_LIBRARY}
    ${OCI_LIBRARY}
    ${OCI_CORE_LIBRARY}
    dl
    m
)

# ----------------------------------------------------
# 输出信息
# ----------------------------------------------------
message(STATUS "可执行文件将生成在: ${CMAKE_BINARY_DIR}")
