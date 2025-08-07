# 量子计算博客部署脚本

Write-Host "🚀 开始部署量子计算博客..." -ForegroundColor Green

# 检查Hugo是否安装
try {
    $hugoVersion = hugo version
    Write-Host "✅ Hugo已安装: $hugoVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Hugo未安装，请先安装Hugo" -ForegroundColor Red
    exit 1
}

# 清理之前的构建
Write-Host "🧹 清理之前的构建..." -ForegroundColor Yellow
if (Test-Path "public") {
    Remove-Item -Recurse -Force "public"
}

# 构建网站
Write-Host "🔨 构建网站..." -ForegroundColor Yellow
hugo --minify

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ 构建失败" -ForegroundColor Red
    exit 1
}

Write-Host "✅ 构建成功" -ForegroundColor Green

# 检查构建结果
$publicDir = "public"
if (Test-Path $publicDir) {
    $files = Get-ChildItem -Recurse $publicDir | Measure-Object
    Write-Host "📁 生成了 $($files.Count) 个文件" -ForegroundColor Green
} else {
    Write-Host "❌ 构建目录不存在" -ForegroundColor Red
    exit 1
}

# 启动本地服务器（可选）
$startServer = Read-Host "是否启动本地服务器进行测试？(y/n)"
if ($startServer -eq "y" -or $startServer -eq "Y") {
    Write-Host "🌐 启动本地服务器..." -ForegroundColor Yellow
    Write-Host "访问地址: http://localhost:1313" -ForegroundColor Cyan
    hugo server -D
}

Write-Host "🎉 部署脚本执行完成！" -ForegroundColor Green 