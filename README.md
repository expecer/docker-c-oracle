# C++ 后端项目 —— 数据开放平台 (开发环境)

本项目提供了一套完全容器化的 C++ 与 Oracle 数据库开发环境。通过封装好的脚本，您可以一键构建、启动和编译项目，无需在本地安装复杂的 Oracle 客户端或编译器。

## 🚀 快速开始 (Quick Start)

### 1. 启动环境
首次使用或需要启动环境时，运行启动脚本。它会自动检查容器状态，必要时构建镜像。

```bash
# 赋予脚本执行权限 (仅首次需要)
chmod +x start.sh compile.sh

# 启动环境 (自动判断是否需要构建)
./start.sh
```

> **注意**：Oracle 数据库容器 (`oracle-db`) 启动需要一定时间（通常 1-2 分钟）。在数据库完全就绪前，连接测试可能会失败，请耐心等待。

### 2. 编译项目
环境启动后，使用编译脚本进行编译。默认使用增量编译，速度极快。

```bash
./compile.sh
```

### 3. 运行测试
编译成功后，进入容器运行生成的可执行文件：

```bash
# 进入开发容器
docker exec -it cpp-dev-env bash

# 运行测试程序
./build/test_oracle
```

---

## 🐘 Oracle 数据库指南 (写给习惯 MySQL 的你)

如果您之前主要使用 MySQL，Oracle 有一些关键概念需要了解，特别是在连接配置上。

### 1. 连接差异对照表

| 概念 | MySQL | Oracle | 本项目配置 |
| :--- | :--- | :--- | :--- |
| **主机 (Host)** | IP 或域名 | IP 或域名 | `oracle-db` (容器内) / `localhost` (外部工具) |
| **端口 (Port)** | 3306 | 1521 | `1521` |
| **库名/实例** | Database Name (如 `mydb`) | **Service Name** (服务名) | `XEPDB1` (默认可插拔数据库) |
| **用户名** | `root` / `user` | `system` / `sys` | `system` |
| **密码** | (自定义) | (自定义) | `123456` |

### 2. 连接字符串格式
在 C++ OCCI 中，连接字符串通常格式为：`host:port/service_name`

*   **MySQL**: `jdbc:mysql://localhost:3306/mydb`
*   **Oracle**: `oracle-db:1521/XEPDB1`

> **重点**: 不要试图连接名为 `XE` 的 SID，请使用 `XEPDB1` 服务名，这是 Oracle 21c XE 推荐的连接方式。

### 3. 使用外部工具连接 (DBeaver / Navicat)
如果您想使用本地的 SQL 工具连接 docker 中的数据库：

*   **主机**: `localhost`
*   **端口**: `1521`
*   **数据库/服务名**: `XEPDB1`
*   **用户名**: `system`
*   **密码**: `123456`

---

## 🛠️ 脚本高级用法

为了应对环境损坏或需要彻底清理的情况，脚本提供了高级参数：

### `start.sh` (环境管理)
*   `./start.sh`: 智能启动（推荐）。如果容器存在则启动，不存在则构建。
*   `./start.sh --build`: **强制构建**。忽略现有的镜像层，强制重新构建镜像。
*   `./start.sh -rebuild`: **灾难恢复**。停止并删除所有容器和网络，清除缓存，彻底重头构建（相当于“恢复出厂设置”）。

### `compile.sh` (编译管理)
*   `./compile.sh`: **增量编译**（推荐）。只编译修改过的文件。
*   `./compile.sh --clean`: **全新编译**。删除 `build` 目录，重新生成 Makefile 并全量编译。

---

## 📂 项目结构

```text
.
├── docker-compose.yml  # 定义 C++ 开发容器和 Oracle 数据库容器
├── Dockerfile          # C++ 环境定义 (基于 Oracle Linux 8，预装 OCCI SDK)
├── CMakeLists.txt      # 解决了 C++11 ABI 兼容性问题的构建配置
├── start.sh            # 智能启动脚本
├── compile.sh          # 智能编译脚本
├── test_oracle.cpp     # Oracle 连接测试代码
└── test_g++.cpp        # 基础 C++ 环境测试代码
```

## ⚠️ 常见问题

**Q: 编译时出现 `undefined reference to ... std::cxx11::basic_string ...`?**
A: 这是经典的 ABI 兼容性问题。本项目已在 `CMakeLists.txt` 中通过定义 `_GLIBCXX_USE_CXX11_ABI=0` 完美解决，确保 C++ 代码能与旧版编译的 Oracle 库兼容。**请勿移除该配置。**

**Q: 运行 `test_oracle` 报错 `ORA-12541: TNS:no listener`?**
A: 数据库还没启动好。Oracle 启动比较慢，请等待 1 分钟后再试。

**Q: 报错 `ORA-24960: the attribute value OCI_ATTR_USERNAME is null`?**
A: 这通常是字符集问题。代码中已通过 `Environment::createEnvironment("UTF8", "UTF8")` 修复。
