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

在项目根目录下执行：

```powershell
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

## 二、发布新版本

### 使用发布脚本（推荐）

在项目根目录下执行，只需传入版本号即可：

```powershell
.\deploy.ps1 -Version 1.0.2
```

脚本会自动完成：更新版本号 → 构建 → 发布到本地仓库目录 → 提交并推送到 GitHub

### 手动发布

如果不想用脚本，也可以手动执行：

```powershell
cd xzz-repo

# 1. 更新版本号
mvn versions:set -DnewVersion=1.0.2 -DgenerateBackupPoms=false

# 2. 构建
mvn clean package -DskipTests

# 3. 发布到本地仓库目录
mvn deploy:deploy-file -DgroupId=com.xiaozhuzhu -DartifactId=xzz-repo -Dversion=1.0.2 -Dpackaging=jar -Dfile=target/xzz-repo-1.0.2.jar -DgeneratePom=true "-Durl=file:../xiaozhuzhu-repo-local" -DrepositoryId=local

# 4. 提交并推送
cd ..
git add .
git commit -m "Deploy xzz-repo 1.0.2"
git push origin main
```

---

## 三、其他项目引用

在其他项目的 `pom.xml` 中添加：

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
        <version>1.0.2</version>
    </dependency>
</dependencies>
```

> 将 `<YOUR_GITHUB_USERNAME>` 替换为你的 GitHub 用户名，`version` 替换为你需要的版本号。

---

## 本地仓库目录结构

```
xiaozhuzhu-repo-local/
└─ com/
   └─ xiaozhuzhu/
      └─ xzz-repo/
         ├─ 1.0.1/
         │  ├─ xzz-repo-1.0.1.jar
         │  └─ xzz-repo-1.0.1.pom
         └─ 1.0.2/
            ├─ xzz-repo-1.0.2.jar
            └─ xzz-repo-1.0.2.pom
```

- **jar**：库文件
- **pom**：依赖描述文件
- **maven-metadata.xml**：版本信息
