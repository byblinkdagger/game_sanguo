# 好友试玩分发

[返回首页](../README.md)

## 哪些文件跟 Git 走

| 文件 | 放在哪里 |
| --- | --- |
| Flutter 源码、平台工程、依赖锁文件 | 进入 Git，方便其他电脑复现构建 |
| 游戏内图片、图标授权、绘制源文件 | `assets/`、`art/` 和 `tool/`，进入 Git |
| README 截图 | `docs/screenshots/`，进入 Git。使用相对路径引用 |
| APK、包含 EXE 的 Windows 完整 ZIP | 留在 `build/`，选择性上传为 GitHub Release 附件 |
| 本机配置、签名私钥、缓存 | 不提交，不上传为附件 |

## 用 GitHub Actions 手动打包

打开 [Release 工作流](https://github.com/byblinkdagger/game_sanguo/actions/workflows/release.yml)，点 **Run workflow**，选择可信的分支（通常为 `main`）和平台，再点 **Run workflow**。普通推送和标签不会触发构建。版本号读取自 `pubspec.yaml`。

| 选项 | 下载后如何使用 |
| --- | --- |
| Android | 解开 Artifact 外层 ZIP，取出 APK 供安装或上传 |
| Windows | Artifact ZIP 就是完整的 x64 运行包，可直接上传。玩家解压后运行 sanguo.exe |
| Both | 两个任务并行运行，可分别下载，单端失败不影响另一端 |

在运行详情底部的 **Artifacts** 下载成品，保留 7 天。工作流只读仓库，不会创建标签、提交文件或发布 Release。两个任务都固定 Flutter 3.35.6 并校验依赖锁文件。Android 使用 JDK 17，Windows 附带 Visual C++ 运行库。

### Android 的签名与升级

首次试跑无需配置。未设置签名时，云端会以临时调试证书签署 Release APK，文件名带 `-preview`，只适合测试。每次构建证书可能不同，与此前本机包也可能不兼容。**请勿为安装预览版而卸载有存档的旧版。**

如需长期分发，在仓库 **Settings → Secrets and variables → Actions → New repository secret** 分别配置以下四项。只配一部分会使 Android 任务报错。

| Secret | 值 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | 专用签名库文件的单行 Base64 内容 |
| `ANDROID_STORE_PASSWORD` | 签名库密码 |
| `ANDROID_KEY_ALIAS` | 密钥别名 |
| `ANDROID_KEY_PASSWORD` | 密钥密码 |

签名库和密码应离线备份，不要将其提交到仓库、贴在 Issue 里或写入日志。为旧用户发更新前，确认构建日志中的证书 SHA-256 与已分发包匹配，并递增版本号和构建号。换用新证书需要另行规划存档迁移。

## 切换应用图标

| 关羽（默认） | 虎符 | 宝箱 |
| --- | --- | --- |
| <img src="../art/icons/guanyu.png" width="116" alt="关羽"> | <img src="../art/icons/tiger.png" width="116" alt="虎符"> | <img src="../art/icons/treasure.png" width="116" alt="宝箱"> |
| `guanyu` | `tiger` | `treasure` |

在项目根目录使用 JDK 17 执行 `java tool/LauncherIcons.java guanyu`，最后一个参数可换成表中的其他名称。提交生成的 Android、Windows 和 iOS 图标文件后重新打包。原图在 `art/icons/`，不会打入 Flutter 游戏资源。

## 在本机准备附件

### Android

```sh
flutter pub get
flutter build apk --release
```

内测包位于 `build/app/outputs/flutter-apk/app-release.apk`。当前 [Android 构建配置](../android/app/build.gradle.kts) 在未指定签名库时使用本机调试签名。首次分发前确定长期使用的签名，后续发包保持一致并递增版本号。更换签名可能导致无法覆盖安装。不要提交签名文件。

### Windows x64

在安装 Flutter SDK 和 Visual Studio C++ 桌面工作负载的 Windows 机器上运行 [构建脚本](../tool/build_windows.cmd)。

```bat
tool\build_windows.cmd
```

脚本将 Release 目录整体压缩为 `build\sanguo-windows-x64.zip`。在另一台 Windows 电脑上解压，启动 `sanguo.exe`，尝试切换窗口、关闭重启、读取存档。确认可用后再分发。源码包和 GitHub 自动生成的 Source code 都不能直接启动游戏。

## 发布内测版

只想给几位朋友体验时，可以使用私有仓库并给他们读取权限。这样也能看到仓库源码。只想分享安装包时，可单独建一个私有分发仓库，仅放版本说明和附件。

1. 推送要发布的提交，确认远程分支包含对应版本。为该提交创建与版本一致的标签，例如 `v0.7.0`，推送标签。
2. 在 GitHub 的 Releases 创建草稿，选择标签，勾选 Pre-release。拖入已验证的附件。Windows 成品未测好时先只传 APK。
3. 写清适用平台、已知问题、存档兼容情况和反馈渠道，核对文件再发布。草稿不会作为正式下载入口发给朋友。

也可在已登录 GitHub CLI 的仓库根目录执行下列命令。示例要求远端已有同名标签，创建后仍是草稿。

```sh
gh release create v0.7.0 build/app/outputs/flutter-apk/app-release.apk --verify-tag --draft --prerelease --title "三国摸鱼传 v0.7.0 好友试玩" --notes "Android 内测。请反馈首次卡关、挂机收益和存档问题。"
```

有经过验证的 Windows 成品后，可在发布草稿前补传。

```sh
gh release upload v0.7.0 build/sanguo-windows-x64.zip
```

参考 [GitHub Releases 管理](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)、[访问权限](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases)、[创建草稿](https://cli.github.com/manual/gh_release_create) 和 [追加附件](https://cli.github.com/manual/gh_release_upload)。
