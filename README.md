# xiaozhuzhu-repo

公共 Maven 仓库，供其他项目作为依赖引用。

---

## 一、推送仓库到 GitHub

### 1. 在 GitHub 上创建仓库

1. 打开 [GitHub](https://github.com)，登录账号
2. 点击右上角 **New** 创建新仓库
3. 填写信息：
   - **Repository name**: `xiaozhuzhu-repo`
   - **Description**: `公共 Maven 依赖仓库`
   - 选择 **Public**（公开，方便其他项目引用）
   - **不要**勾选 "Initialize this repository with a README"
4. 点击 **Create repository**

### 2. 本地推送到 GitHub

在项目根目录 `d:\sowftware\info\xiaozhuzhu-repo` 下执行：

```bash
# 初始化 Git（如果尚未初始化）
git init

# 添加所有文件到暂存区
git add .

# 首次提交
git commit -m "Initial commit: xiaozhuzhu-repo"

# 添加远程仓库（将 <YOUR_GITHUB_USERNAME> 替换为你的 GitHub 用户名）
git remote add origin https://github.com/<YOUR_GITHUB_USERNAME>/xiaozhuzhu-repo.git

# 推送到 GitHub
git branch -M main
git push -u origin main
```

---

## 二、其他项目引用本仓库

有两种方式可以让其他项目使用本仓库中的依赖：

### 方式一：使用 JitPack（推荐，最简单）

[JitPack](https://jitpack.io) 可以直接从 GitHub 仓库构建 Maven 依赖，无需额外配置。

**1. 在本仓库根目录确保有 `pom.xml`，然后打 Tag 发布版本：**

```bash
git tag v1.0.1
git push origin v1.0.1
```

**2. 在其他项目的 `pom.xml` 中添加仓库和依赖：**

```xml
<repositories>
    <repository>
        <id>jitpack.io</id>
        <url>https://jitpack.io</url>
    </repository>
</repositories>

<dependencies>
    <dependency>
        <groupId>com.github.<YOUR_GITHUB_USERNAME></groupId>
        <artifactId>xiaozhuzhu-repo</artifactId>
        <version>v1.0.1</version>
    </dependency>
</dependencies>
```

> 将 `<YOUR_GITHUB_USERNAME>` 替换为你的 GitHub 用户名。

---

### 方式二：使用 GitHub 原始地址作为 Maven 仓库

直接通过 GitHub 仓库的 raw 地址引用已构建好的 jar。

**1. 确保 `xiaozhuzhu-repo-local` 目录已推送到 GitHub：**

```bash
# 先将本地仓库目录发布到项目根目录下
mvn deploy:deploy-file \
  -DgroupId=com.xiaozhuzhu \
  -DartifactId=xzz-repo \
  -Dversion=1.0.1 \
  -Dpackaging=jar \
  -Dfile=xzz-repo/target/xzz-repo-1.0.1.jar \
  -DgeneratePom=true \
  -Durl=file://D:/sowftware/info/xiaozhuzhu-repo/xiaozhuzhu-repo-local \
  -DrepositoryId=local

# 提交并推送
git add xiaozhuzhu-repo-local/
git commit -m "Deploy xzz-repo 1.0.1"
git push origin main
```

**2. 在其他项目的 `pom.xml` 中添加仓库：**

```xml
<repositories>
    <repository>
        <id>xiaozhuzhu-repo</id>
        <url>https://raw.githubusercontent.com/<YOUR_GITHUB_USERNAME>/xiaozhuzhu-repo/main/xiaozhuzhu-repo-local</url>
    </repository>
</repositories>

<dependencies>
    <dependency>
        <groupId>com.xiaozhuzhu</groupId>
        <artifactId>xzz-repo</artifactId>
        <version>1.0.1</version>
    </dependency>
</dependencies>
```

---

### 方式三：使用 GitHub Packages

**1. 在 GitHub 仓库中创建 Package（通过 GitHub Actions 自动发布）：**

在项目根目录创建 `.github/workflows/maven-publish.yml`：

```yaml
name: Maven Package

on:
  release:
    types: [created]

jobs:
  publish:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          java-version: '8'
          distribution: 'temurin'
      - name: Publish to GitHub Packages
        run: mvn deploy
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

**2. 在 `xzz-repo/pom.xml` 中配置 distributionManagement：**

```xml
<distributionManagement>
    <repository>
        <id>github</id>
        <name>GitHub Packages</name>
        <url>https://maven.pkg.github.com/<YOUR_GITHUB_USERNAME>/xiaozhuzhu-repo</url>
    </repository>
</distributionManagement>
```

**3. 在其他项目中引用：**

```xml
<repositories>
    <repository>
        <id>github</id>
        <url>https://maven.pkg.github.com/<YOUR_GITHUB_USERNAME>/xiaozhuzhu-repo</url>
    </repository>
</repositories>
```

> **注意**：使用 GitHub Packages 时，其他项目需要在 `~/.m2/settings.xml` 中配置 GitHub Token 进行认证。

---

## 三、发布新版本流程

```bash
# 1. 构建新版本
cd xzz-repo
mvn clean package

# 2. 发布到本地仓库目录
mvn deploy:deploy-file \
  -DgroupId=com.xiaozhuzhu \
  -DartifactId=xzz-repo \
  -Dversion=<NEW_VERSION> \
  -Dpackaging=jar \
  -Dfile=target/xzz-repo-<NEW_VERSION>.jar \
  -DgeneratePom=true \
  -Durl=file://D:/sowftware/info/xiaozhuzhu-repo/xiaozhuzhu-repo-local \
  -DrepositoryId=local

# 3. 提交并推送
cd ..
git add .
git commit -m "Release xzz-repo <NEW_VERSION>"
git push origin main

# 4.（如使用 JitPack）打 Tag
git tag v<NEW_VERSION>
git push origin v<NEW_VERSION>
```

---

## 本地仓库目录结构

```
xiaozhuzhu-repo-local/
└─ com/
   └─ xiaozhuzhu/
      └─ xzz-repo/
         └─ 1.0.1/
            ├─ xzz-repo-1.0.1.jar
            └─ xzz-repo-1.0.1.pom
```

- **jar**：库文件
- **pom**：依赖描述文件
- **maven-metadata.xml**：版本信息
