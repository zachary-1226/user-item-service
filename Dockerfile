# 使用轻量级官方 Python 3.10 slim 基础镜像
FROM python:3.10-slim

# 设置容器内的全局工作目录
WORKDIR /app

# 设置 Python 环境变量，防止 Python 生成 .pyc 文件以及启用无缓冲输出（更利于容器日志收集）
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# 安装系统级基础工具（若有需要，在此处扩展。当前项目为 SQLite + FastAPI，无特殊系统库要求）
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# 先单独拷贝依赖文件，以利用 Docker 镜像层缓存
COPY requirements.txt /app/

# 安装 Python 依赖，清理 pip 缓存以减小镜像体积
RUN pip install --no-cache-dir -r requirements.txt

# 将当前目录下的所有文件（包含 .git 历史目录）拷贝到容器的 /app 目录下
COPY . /app/

# 暴露 FastAPI 默认运行端口 8000
EXPOSE 8000

# 默认启动命令：使用 uvicorn 运行服务，并绑定至 0.0.0.0 的 8000 端口
CMD ["uvicorn", "service:app", "--host", "0.0.0.0", "--port", "8000"]
