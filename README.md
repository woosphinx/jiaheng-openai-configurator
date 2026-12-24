# WorkBuddy Open AI 配置器（macOS 版）

一个**自用**的 macOS 小工具，用来给 WorkBuddy 一键配置三个自定义模型档位。

仅支持 Apple Silicon（M1 / M2 / M3 / M4 等 M 系列芯片），系统要求 macOS 11 及以上。

> 本项目只是个人自用工具，按自己的使用场景编写；欢迎 fork 后自行修改成适合自己的版本。

## 功能简介

- 使用前确认：提示先自行下载、安装并登录 WorkBuddy，并确认 WorkBuddy 正在运行。
- 一次输入：只需输入一次 sub2api API Key，三个档位共用。
- 自动配置：写入 `~/.workbuddy/models.json`，写入前自动备份原配置，写入后读回校验。
- 三档模型：

| 备注名 | 模型 ID | 默认思考强度 |
| --- | --- | --- |
| 复杂任务 | `gpt-6.3-astra` | 高 |
| 日常主力 | `gpt-6.2-sol` | 中 |
| 简单任务 | `gpt-6-luna` | 不启用思考（快速模式） |

- 配置完成后在界面展示三档用途说明、一句话总结和重要提示。
- 界面为 Swift + AppKit 原生实现，只依赖 macOS 自带框架，不依赖 .NET、VC++ 等额外运行库。
- API Key 由使用者在运行时输入，只保存在本机 WorkBuddy 配置文件中；本工具不联网上传，也不留存 Key。仓库中不含任何真实 API Key。

## 重要提示

- 试用期限内额度有限，请按需使用，避免无意义的批量调用。
- 不得以任何方式泄露、转借或公开 API Key。
- 后台有用量监控，异常用量将被停用。

## 在 Mac 上构建

要求：M 系列 Mac，已安装 Xcode Command Line Tools。

```bash
xcode-select --install
bash build-macos.sh
```

构建脚本会自动完成：编译 arm64 可执行文件、组装 `.app`、ad-hoc 签名、用假 Key 运行自检，并在 `dist/` 下生成：

- `WorkBuddy Open AI 配置器.app`
- `WorkBuddy Open AI 配置器-macOS-arm64.zip`（内含 `.app` 和 `使用说明.txt`）

本应用采用本机 ad-hoc 签名，未做 Apple 公证。首次打开请右键点击 `.app`，选择“打开”；也可参考 `使用说明-macOS.txt` 中的说明。

## 使用 GitHub Actions 构建

仓库已包含 `.github/workflows/build-macos.yml`。推送到 `main` 分支或手动运行 `Build macOS (Apple Silicon)` 工作流，即可在 GitHub 的 macOS runner 上自动构建，并下载 Artifact：

`WorkBuddy-Configurator-macOS-arm64`

## 配置文件位置

默认写入：`~/.workbuddy/models.json`

如需调试到其他目录，可直接运行可执行文件并设置环境变量 `WORKBUDDY_CONFIG_DIR`：

```bash
WORKBUDDY_CONFIG_DIR=/tmp/wb-test "./dist/WorkBuddy Open AI 配置器.app/Contents/MacOS/WorkBuddyConfigurator"
```

如果 macOS 版 WorkBuddy 的实际配置目录不是 `~/.workbuddy`，请把 `Sources/ConfigManager.swift` 中的默认路径改成实际路径后重新构建。

## 目录结构

- `Sources/main.swift`：程序入口与 `--selftest` 自检模式
- `Sources/ConfigManager.swift`：配置读写、备份、校验与 WorkBuddy 运行检测
- `Sources/UI.swift`：三页 AppKit 界面
- `Resources/Info.plist`：`.app` 元数据
- `build-macos.sh`：本机构建、签名、自检与打包脚本
- `使用说明-macOS.txt`：操作说明
- `.github/workflows/build-macos.yml`：GitHub Actions 自动构建

## 许可证

本项目采用 [MIT License](LICENSE)。欢迎 fork 后自行修改。

WorkBuddy 及相关商标归其权利人所有，本项目为个人自用工具，与 WorkBuddy 官方无关。