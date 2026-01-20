#!/bin/bash

# 智能启动脚本：检查容器是否存在，并提供强制构建和完全重建选项。

# 容器名称
CONTAINER_NAME="cpp-dev-env"

# 检查传入的参数
if [ "$1" == "-rebuild" ]; then
    echo "检测到 -rebuild 参数，将清除所有容器、网络和构建缓存，然后强制重新构建..."
    # 停止并移除旧容器、网络
    docker-compose down
    # 不使用缓存重新构建，并启动
    docker-compose up -d --build --no-cache

elif [ "$1" == "--build" ]; then
    echo "检测到 --build 参数，将强制重新构建并启动..."
    docker-compose up -d --build
else
    # 检查容器是否已经存在（无论运行还是停止）
    EXISTING_CONTAINER=$(docker ps -a -q -f name="^${CONTAINER_NAME}$")

    if [ -z "$EXISTING_CONTAINER" ]; then
        echo "容器 ${CONTAINER_NAME} 不存在。首次构建并启动..."
        docker-compose up -d --build
    else
        echo "容器 ${CONTAINER_NAME} 已存在。正在启动..."
        docker-compose start
    fi
fi

# 最终状态检查
if [ "$(docker ps -q -f name=^${CONTAINER_NAME}$)" ]; then
    echo "容器 ${CONTAINER_NAME} 正在运行."
    echo "您可以使用以下命令进入容器: docker exec -it ${CONTAINER_NAME} bash"
else
    echo "出现问题！容器 ${CONTAINER_NAME} 未能成功启动。"
    echo "如果遇到问题，可以尝试使用 ./start.sh --build 或 ./start.sh -rebuild 参数。"
fi
