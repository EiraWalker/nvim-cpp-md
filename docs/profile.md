# Windows Neovim 通用配置快照

## 两套入口

| 目录 | 用途 |
| --- | --- |
| [`profile/`](../profile/) | 日常 Neovim 通用配置。保留原有设置、按键、自动命令、启用的插件及其版本；不依赖学习项目配置。 |
| [`nvim/`](../nvim/) | 原有的独立 C++ Notebook 最小配置。只想试 Molten 与 Quarto 时用这套。 |
| [`projects/learning/`](../projects/learning/) | 唯一收录的项目级配置，对应本机 `D:/code/learning`。不从通用配置主动加载。 |

`profile/lua/plugins/clangd.lua` 保留通用的 root 检测、编译数据库发现、补全和 LSP 按键。已移除仅匹配其他项目路径的分流、诊断过滤和生成逻辑。用户级 clangd YAML 的全部规则都只针对其他项目，没有归档。Avante 在现场配置中已禁用，仓库保留当前启用的 GitHub Copilot 配置，不含 AI 登录数据。

## 配置地图

- `profile/init.lua`：按键前缀、`retrobox` 配色、默认缩进、Markdown 标题跳转、lazy.nvim，以及项目 `.nvim.lua` 的 `exrc` 开关。
- `profile/after/indent/cpp.lua`：C++ 的 class 访问标签缩进。
- `profile/lua/plugins/`：Aerial、Dropbar、Telescope、QuickUI、自动括号、Copilot、clangd、Roslyn、Tree-sitter / Render Markdown、Molten、Quarto。
- `profile/lua/config/aerial_lsp_empty.lua`：处理 LSP 返回空符号时 Aerial 的大纲状态。
- `profile/plugin/cpp-notebook.lua`：自动识别 `*.cpp.md`、在当前 buffer 启动内核和绑定 `\rc`。
- `profile/lazy-lock.json`：启用的插件及其依赖的版本快照。不包含插件代码、解析器、二进制文件或运行数据。

## 隔离试用

在 PowerShell 中把 `profile/` **内容**复制到一个尚不存在的 `%LOCALAPPDATA%/nvim-shared-profile`，然后用 `NVIM_APPNAME=nvim-shared-profile` 启动 Neovim，让它按正常配置目录规则加载。不要覆盖 `%LOCALAPPDATA%/nvim`。例如在仓库根目录运行：

```powershell
$dest = Join-Path $env:LOCALAPPDATA 'nvim-shared-profile'
if (Test-Path $dest) { throw "Profile already exists: $dest" }
Copy-Item -LiteralPath .\profile -Destination $dest -Recurse
$env:NVIM_APPNAME = 'nvim-shared-profile'
nvim
```

第一次启动会安装插件。把 Git、clangd、Tree-sitter CLI 和编译器配置好再试。Copilot 使用本机现有 GitHub 登录与 Node.js；Roslyn 依赖本机的语言服务器。Molten 与 Quarto 保留原机的工具路径。若工具位置不同，可改隔离副本中的 `molten.lua`、`quarto.lua`，或直接使用支持环境变量的最小版 `nvim/`。打开 `*.cpp.md` 前按主 README 安装 parser、注册 kernelspec，并运行 `:UpdateRemotePlugins`。

运行中的 Neovim、用户原件、信任库、工作区缓存和凭证都不属于这份快照。
