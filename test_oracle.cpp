#include <iostream>
#include <occi.h> // OCCI 头文件，由 Oracle Instant Client Devel 包提供

using namespace oracle::occi;

int main() {
    // --- 连接信息 ---
    // 用户名，对于 Oracle XE，默认为 "system"
    const std::string user = "system";
    
    // 密码，您在 docker-compose.yml 中设置的密码
    // !!! 重要: 请将 "your_strong_password" 替换为您的真实密码 !!!
    const std::string password = "123456";
    
    // 连接字符串
    // oracle-db 是我们在 docker-compose.yml 中定义的服务名
    // Docker 的内部 DNS 会将其解析到正确的容器 IP
    // XEPDB1 是 Oracle XE 21c 的默认可插拔数据库 (Pluggable Database)
    const std::string connect_string = "oracle-db:1521/XEPDB1";

    Environment* env = nullptr;
    Connection* conn = nullptr;

    try {
        // 1. 创建 OCCI 环境，并明确指定字符集为 UTF-8
        // 这是解决 ORA-24960 错误的关键
        env = Environment::createEnvironment("UTF8", "UTF8");
        if (!env) {
            std::cerr << "Failed to create OCCI Environment." << std::endl;
            return 1;
        }

        // 2. 尝试建立数据库连接
        std::cout << "Attempting to connect to " << connect_string << "..." << std::endl;
        conn = env->createConnection(user, password, connect_string);

        if (conn) {
            std::cout << "Successfully connected to Oracle Database." << std::endl;
            // 3. 断开连接
            env->terminateConnection(conn);
        } else {
            // 这通常不会发生，因为 createConnection 会在失败时抛出异常
            std::cerr << "Connection object is null, but no exception was thrown." << std::endl;
        }

    } catch (const SQLException& ex) {
        // 捕获并打印任何 OCI 错误
        std::cerr << "Oracle Error: " << ex.what() << std::endl;
        
        // 释放资源并返回错误码
        if (env && conn) {
            env->terminateConnection(conn);
        }
        if (env) {
            Environment::terminateEnvironment(env);
        }
        return 1;
    }

    // 4. 释放环境资源
    if (env) {
        Environment::terminateEnvironment(env);
    }

    return 0;
}
