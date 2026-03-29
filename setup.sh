#!/bin/bash

# AI Agent 工作流编排平台 - 快速启动脚本
# Linux/Mac 版本

echo "========================================"
echo "AI Agent Workflow Platform Setup"
echo "========================================"
echo ""

# 检查 Java 环境
echo "[1/5] 检查 Java 环境..."
if command -v java &> /dev/null; then
    java_version=$(java -version 2>&1 | head -n 1)
    echo "✓ Java 已安装：$java_version"
else
    echo "✗ 错误：未检测到 Java 环境，请先安装 JDK 17+"
    exit 1
fi

# 检查 Node.js 环境
echo "[2/5] 检查 Node.js 环境..."
if command -v node &> /dev/null; then
    node_version=$(node --version)
    echo "✓ Node.js 已安装：$node_version"
else
    echo "✗ 错误：未检测到 Node.js，请先安装 Node.js 18+"
    exit 1
fi

# 初始化数据库
echo "[3/5] 初始化数据库..."
read -p "请输入 MySQL root 密码（直接回车使用默认密码 'root'）: " db_password
db_password=${db_password:-root}

if mysql -u root -p"$db_password" < database/schema.sql 2>/dev/null; then
    echo "✓ 数据库初始化成功"
else
    echo "✗ 警告：数据库初始化失败，请手动执行 database/schema.sql"
fi

# 安装前端依赖
echo "[4/5] 安装前端依赖..."
cd frontend
if npm install; then
    echo "✓ 前端依赖安装完成"
else
    echo "✗ 错误：前端依赖安装失败"
    cd ..
    exit 1
fi
cd ..

# 配置后端
echo "[5/5] 配置后端..."
echo "请编辑 backend/src/main/resources/application.properties 文件，配置数据库连接信息"
echo "或者按回车跳过，稍后手动配置"
read

echo ""
echo "========================================"
echo "安装完成！"
echo "========================================"
echo ""
echo "启动步骤："
echo ""
echo "1. 启动后端服务:"
echo "   cd backend"
echo "   mvn spring-boot:run"
echo ""
echo "2. 启动前端开发服务器:"
echo "   cd frontend"
echo "   npm run dev"
echo ""
echo "3. 访问应用:"
echo "   http://localhost:5173"
echo ""
echo "详细文档请参考 docs/ 目录下的文档"
echo ""
