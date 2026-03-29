# AI Agent 工作流编排平台 - 快速启动脚本
# Windows PowerShell 版本

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AI Agent Workflow Platform Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查 Java 环境
Write-Host "[1/5] 检查 Java 环境..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1 | Select-String "version"
    Write-Host "✓ Java 已安装：$javaVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ 错误：未检测到 Java 环境，请先安装 JDK 17+" -ForegroundColor Red
    exit 1
}

# 检查 Node.js 环境
Write-Host "[2/5] 检查 Node.js 环境..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js 已安装：$nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ 错误：未检测到 Node.js，请先安装 Node.js 18+" -ForegroundColor Red
    exit 1
}

# 初始化数据库
Write-Host "[3/5] 初始化数据库..." -ForegroundColor Yellow
$dbConfig = Read-Host "请输入 MySQL root 密码（直接回车使用默认密码 'root'）"
if ([string]::IsNullOrEmpty($dbConfig)) {
    $dbConfig = "root"
}

try {
    mysql -u root -p"$dbConfig" < database/schema.sql
    Write-Host "✓ 数据库初始化成功" -ForegroundColor Green
} catch {
    Write-Host "✗ 警告：数据库初始化失败，请手动执行 database/schema.sql" -ForegroundColor Yellow
}

# 安装前端依赖
Write-Host "[4/5] 安装前端依赖..." -ForegroundColor Yellow
Set-Location frontend
try {
    npm install
    Write-Host "✓ 前端依赖安装完成" -ForegroundColor Green
} catch {
    Write-Host "✗ 错误：前端依赖安装失败" -ForegroundColor Red
    Set-Location ..
    exit 1
}
Set-Location ..

# 配置后端
Write-Host "[5/5] 配置后端..." -ForegroundColor Yellow
$configFile = "backend/src/main/resources/application.properties"
Write-Host "请编辑 $configFile 文件，配置数据库连接信息" -ForegroundColor Yellow
Write-Host "或者按回车跳过，稍后手动配置" -ForegroundColor Gray
Read-Host

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "安装完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "启动步骤：" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. 启动后端服务:" -ForegroundColor White
Write-Host "   cd backend" -ForegroundColor Gray
Write-Host "   mvn spring-boot:run" -ForegroundColor Gray
Write-Host ""
Write-Host "2. 启动前端开发服务器:" -ForegroundColor White
Write-Host "   cd frontend" -ForegroundColor Gray
Write-Host "   npm run dev" -ForegroundColor Gray
Write-Host ""
Write-Host "3. 访问应用:" -ForegroundColor White
Write-Host "   http://localhost:5173" -ForegroundColor Gray
Write-Host ""
Write-Host "详细文档请参考 docs/ 目录下的文档" -ForegroundColor Yellow
Write-Host ""
