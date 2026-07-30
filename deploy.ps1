# PowerShell 发布脚本
# 用法: .\deploy.ps1 -Version 1.0.2

param(
    [Parameter(Mandatory=$true)]
    [string]$Version
)

Write-Host "开始发布版本: $Version" -ForegroundColor Green

# 1. 更新 pom.xml 版本号
Write-Host "`n[1/5] 更新版本号: $Version" -ForegroundColor Cyan
cd xzz-repo
mvn versions:set "-DnewVersion=$Version" -DgenerateBackupPoms=false
if ($LASTEXITCODE -ne 0) {
    Write-Host "更新版本号失败!" -ForegroundColor Red
    cd ..
    exit 1
}

# 2. 构建新版本
Write-Host "`n[2/5] 构建项目..." -ForegroundColor Cyan
mvn clean package -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Host "构建失败!" -ForegroundColor Red
    cd ..
    exit 1
}

# 3. 发布到本地仓库目录
Write-Host "`n[3/5] 发布到本地仓库..." -ForegroundColor Cyan
$jarFile = "target/xzz-repo-$Version.jar"
if (-not (Test-Path $jarFile)) {
    Write-Host "找不到 jar 文件: $jarFile" -ForegroundColor Red
    cd ..
    exit 1
}

mvn deploy:deploy-file `
    "-DgroupId=com.xiaozhuzhu" `
    "-DartifactId=xzz-repo" `
    "-Dversion=$Version" `
    "-Dpackaging=jar" `
    "-Dfile=$jarFile" `
    "-DgeneratePom=true" `
    "-Durl=file:$PWD/../xiaozhuzhu-repo-local" `
    "-DrepositoryId=local"

if ($LASTEXITCODE -ne 0) {
    Write-Host "发布失败!" -ForegroundColor Red
    cd ..
    exit 1
}

# 4. 提交并推送
Write-Host "`n[4/5] 提交到 Git..." -ForegroundColor Cyan
cd ..
git add .
git commit -m "Deploy xzz-repo $Version"
git push origin main

if ($LASTEXITCODE -ne 0) {
    Write-Host "Git 推送失败!" -ForegroundColor Red
    exit 1
}

Write-Host "`n[5/5] 发布完成!" -ForegroundColor Green
Write-Host "其他项目现在可以使用以下依赖:" -ForegroundColor Yellow
Write-Host ""
Write-Host "<dependency>" -ForegroundColor White
Write-Host "    <groupId>com.xiaozhuzhu</groupId>" -ForegroundColor White
Write-Host "    <artifactId>xzz-repo</artifactId>" -ForegroundColor White
Write-Host "    <version>$Version</version>" -ForegroundColor White
Write-Host "</dependency>" -ForegroundColor White
