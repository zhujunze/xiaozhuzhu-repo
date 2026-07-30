# Deploy script
# Usage: .\deploy.ps1 -Version 1.0.2

param(
    [Parameter(Mandatory=$true)]
    [string]$Version
)

Write-Host "Deploying version: $Version" -ForegroundColor Green

# 1. Update pom.xml version
Write-Host "`n[1/5] Updating version: $Version" -ForegroundColor Cyan
cd xzz-repo
mvn versions:set "-DnewVersion=$Version" -DgenerateBackupPoms=false
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to update version!" -ForegroundColor Red
    cd ..
    exit 1
}

# 2. Build
Write-Host "`n[2/5] Building project..." -ForegroundColor Cyan
mvn clean package -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    cd ..
    exit 1
}

# 3. Deploy to local repo
Write-Host "`n[3/5] Deploying to local repo..." -ForegroundColor Cyan
$jarFile = "target/xzz-repo-$Version.jar"
if (-not (Test-Path $jarFile)) {
    Write-Host "Jar file not found: $jarFile" -ForegroundColor Red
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
    Write-Host "Deploy failed!" -ForegroundColor Red
    cd ..
    exit 1
}

# 4. Commit and push
Write-Host "`n[4/5] Committing to Git..." -ForegroundColor Cyan
cd ..
git add .
git commit -m "Deploy xzz-repo $Version"
git push origin main

if ($LASTEXITCODE -ne 0) {
    Write-Host "Git push failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`n[5/5] Deploy complete!" -ForegroundColor Green
Write-Host "Other projects can now use this dependency:" -ForegroundColor Yellow
Write-Host ""
Write-Host "<dependency>" -ForegroundColor White
Write-Host "    <groupId>com.xiaozhuzhu</groupId>" -ForegroundColor White
Write-Host "    <artifactId>xzz-repo</artifactId>" -ForegroundColor White
Write-Host "    <version>$Version</version>" -ForegroundColor White
Write-Host "</dependency>" -ForegroundColor White
