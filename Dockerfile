#使用 Oracle Linux 8 作为基础镜像
FROM oraclelinux:8

# 为了绕过潜在的SSL/网络问题，此 Dockerfile 将仓库 URL 从 HTTPS 切换到 HTTP。
# 这是在某些防火墙后的构建环境中的常见解决方法。
# DNF 仍然会使用 GPG 密钥验证包的完整性。
RUN \
    # 将基础操作系统仓库文件切换为使用 HTTP
    sed -i 's|https|http|g' /etc/yum.repos.d/oracle-linux-ol8.repo && \
    # 安装 EPEL 和 Instant Client 的仓库配置
    dnf -y install oracle-epel-release-el8 oracle-instantclient-release-el8 && \
    # 将新添加的仓库文件也切换为使用 HTTP
    sed -i 's|https|http|g' /etc/yum.repos.d/oracle-epel-ol8.repo && \
    sed -i 's|https|http|g' /etc/yum.repos.d/oracle-instantclient-ol8.repo && \
    # 现在，安装所有必需的包
    dnf -y install \
    oracle-instantclient-basic \
    oracle-instantclient-devel \
    gcc-c++ \
    gcc \
    cmake \
    make \
    gdb \
    # 清理 dnf 缓存以减小镜像大小
    && dnf clean all

# RPM 包会自动配置动态链接库路径，但设置环境变量是好的做法。
# Instant Client 安装在 /usr/lib/oracle/21/client64/
ENV LD_LIBRARY_PATH=/usr/lib/oracle/21/client64/lib
ENV PATH=$PATH:/usr/lib/oracle/21/client64/bin

# 将工作目录设置为 /app，您的项目代码将挂载到此处
WORKDIR /app
