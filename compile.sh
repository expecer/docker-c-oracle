#!/bin/bash

# 智能编译脚本：
# 默认使用增量编译以提高速度。
# 提供 --clean 参数用于彻底重新编译。

echo "在 cpp-dev-env 容器内执行编译..."

# 将外部脚本的第一个参数 ($1) 安全地传递给 docker exec 内部的脚本
# 'bash -c "..."' 后面的 '--' 是一个占位符，代表脚本名($0)，
# 这样 "$1" 就会成为容器内脚本的第一个参数。
docker exec -it cpp-dev-env /bin/bash -c '
# 如果任何命令失败，脚本将立即退出
set -e

# 检查是否传入了 --clean 参数
if [ "$1" == "--clean" ]; then
    echo "检测到 --clean 参数，正在清理之前的构建目录..."
    if [ -d "build" ]; then
        rm -rf build
        echo "构建目录已清理。"
    fi
fi

# 创建构建目录（如果它不存在）
# -p 标志可以确保在目录已存在时不会报错
echo "确保构建目录存在..."
mkdir -p build
cd build

# 运行 CMake 来配置项目（CMake 本身很智能，只在需要时更新）
echo "运行 CMake..."
cmake ..

# 运行 Make 进行编译（Make 会自动进行增量编译）
echo "运行 Make..."
make
' -- "$1"

echo "编译流程执行完毕。"