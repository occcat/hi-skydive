<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**说一句「Hi Skydive」，在 Mac 上开始 Skydive 语音交互，无需 Siri。**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/%E4%B8%8B%E8%BD%BD%20macOS%20%E7%89%88-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="下载 macOS 版 · v1.0.0 DMG"></a>
</p>

<p><a href="README.md">English</a> · <b>简体中文</b> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">安装</a> · <a href="#first-use">快速上手</a> · <a href="docs/setup.md">常见问题</a> · <a href="docs/testing.md">测试</a> · <a href="LICENSE">MIT 许可证</a></p>

</div>

Hi Skydive 是一款独立开发的 macOS 菜单栏小工具，配合 [ChatGPT 桌面版中的 Skydive](https://openai.com/index/meet-skydive/) 使用。它在本机识别口令，释放麦克风后让 Skydive 开始收音。

> **试一试**　单独说一句 **Hi Skydive**。等 Skydive 显示 **Talk or type**，再说「帮我总结正在看的网页」。等待期间说的话不会补发给 Skydive。

## 特性

| 功能 | 工作方式 |
| --- | --- |
| **本地识别** | 使用 macOS 自带的美式英语听写模型，不保存录音或对话文本。 |
| **直接进入语音** | 优先调用 **Session → Start Voice**，避免普通快捷键沿用上次的文字输入模式。 |
| **保留当前会话** | Skydive 正在使用语音或处于静音状态时等待，不会自行解除静音。会话结束后再恢复监听。 |
| **可见的控制入口** | 点击顶部菜单栏麦克风或 Dock 图标，可以查看状态、暂停、恢复或退出。 |
| **分步排查** | 可分别测试音频样例、真人口令和 Skydive 唤醒。登录自启由你选择是否启用。 |

<a id="install"></a>

## 安装

**Hi Skydive 仅支持 macOS，不支持 Windows。**

**[下载 DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

打开磁盘映像，将 **Hi Skydive** 拖到「应用程序」文件夹，再从那里启动。通用安装包已经过 Developer ID 签名和 Apple 公证，无需 Xcode 或开发者账号。

需要 macOS 26 或更高版本、本机已安装的 **en_US** 听写模型和 [Mac 版 ChatGPT 中的 Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac)。请先打开一次 Skydive，让它保持在后台。

[发行说明与校验值](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

<img src="docs/assets/installer.png" alt="将 Hi Skydive 拖入应用程序文件夹" width="540">

### 从源码构建

源码构建需要 Swift 6.2 及以上的工具链和 macOS 26 或更新的 SDK。

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

上述命令会在项目目录中生成本地签名的应用。构建使用 Swift Package Manager 和 Apple 命令行工具，无第三方包依赖。无需开发者账号、API 密钥或 `.env`。如需使用下方脚本，请把应用留在项目目录。

<a id="first-use"></a>

## 快速上手

源码构建版可以从菜单栏打开 **使用引导…**，依次允许 **麦克风** 和 **辅助功能**。选 **试试口令** 可在本机练习，也可以直接选 **开始使用**。以后可从 **权限设置** 查看或更改授权。下载的 v1.0.0 请按下方第 1、2 步授权。

1. 点击顶部麦克风，选择 **允许辅助功能…**。在「系统设置 → 隐私与安全性 → 辅助功能」中为 **Hi Skydive** 打开权限。
2. 再次点击麦克风，选择 **允许麦克风…** 并同意。Hi Skydive 和 Skydive 各自需要授权。
3. 实心麦克风表示正在监听。单独说 **Hi Skydive**，等看到 **Talk or type** 后再说需求。
4. 点击 **暂停监听** 或 **恢复监听** 控制口令识别。选择 **退出 Hi Skydive** 只会退出助手。已开启的语音会话需要在 Skydive 中结束。

麦克风上有斜线表示暂停或等待，打开菜单可以查看原因。Skydive 麦克风静音时会话可能还在进行，结束会话后才会恢复监听。

## 分步测试

以下命令在源码目录中执行。先在菜单栏暂停助手，再用终端测试麦克风。终端可能需要单独授权。

| 命令 | 作用 |
| --- | --- |
| `./run --check` | 查看当前终端权限、模型、Skydive 状态和快捷键。 |
| `./run --dry-run` | 麦克风识别到一次口令后退出，不操作 Skydive。 |
| `./run --wake` | 跳过口令，立即尝试开启**真实语音会话**。 |
| `./run --once` | 听到口令后尝试唤醒一次并退出。 |
| `./run` | 在前台持续监听，按 Control+C 停止。 |
| `./run --file sample.aiff` | 本地音频测试，不开麦、不唤醒。退出码 0 表示命中，2 表示未命中，1 表示出错。 |
| `swift test` 和 `./test` | 分别运行口令匹配测试和 7 个合成音频样例。 |

## 原理与限制

[Apple 本地听写](https://developer.apple.com/videos/play/wwdc2025/277/)有时会把 Hi 听成 High，把 Skydive 拆成 Sky Dive。助手兼容这些写法，在结果稳定后匹配一句独立的口令。噪声、他人的声音或扬声器播放都可能误触。它不能验证说话人身份，持续监听也会耗电。

程序依赖 Skydive 的英文辅助功能控件，可以展开语音面板、点击 **Speak to Skydive** 或打开输入框。只有在确认快捷键配置后，才会把 Control+Space 作为最后的备选。这个组合键也可能用于切换输入法。约十秒后仍未进入语音时，请检查 Skydive 窗口和网络连接。

本地识别仅覆盖唤醒阶段。后续对话由 Skydive 按自身权限及服务条款处理。本项目由社区独立开发，与 OpenAI 无隶属关系。

## 更多文档

- [本地构建、开发者签名与可选的登录自启](docs/setup.md)
- [项目结构与麦克风交接](docs/development.md)
- [分级测试与手动验证](docs/testing.md)
- [维护者指南](AGENTS.md) · [反馈问题](https://github.com/occcat/hi-skydive/issues)

## 贡献说明

我们不接受外部 PR。如果你有自己的想法，欢迎 [Fork 本仓库](https://github.com/occcat/hi-skydive/fork)，在自己的版本中实现。
