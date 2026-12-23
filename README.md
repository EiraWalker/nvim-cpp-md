# nvim-cpp-md

本仓库收录 Windows Neovim 的日常通用配置、`D:/code/learning` 的项目配置，以及一套单独可用的 C++ Notebook 配置。

- 看日常配置：[`profile/`](profile/) 和[配置地图](docs/profile.md)。
- 看学习项目：[`projects/learning/`](projects/learning/)。其他项目的定制未收录。
- 只想运行 C++ Notebook：用 [`nvim/`](nvim/) 下的最小配置，见下方步骤。Molten 执行并显示输出，xeus-cpp 提供 Jupyter 内核，Quarto 与 Otter 识别文档代码块。

## 怎么用

| 文件 | 操作 |
| --- | --- |
| `*.cpp.md` | 写 `cpp` 围栏代码块。打开即启动 `xcpp20`，不会自动执行。看到 Molten 提示就绪后，在代码块内按 `\rc`。 |
| `*.qmd` | YAML 头写 `jupyter: xcpp20`，代码块用 `{cpp}`。先运行 `:MoltenInit xcpp20`，等内核就绪后按 `\rc`。也可用 `:QuartoPreview` 执行并预览整份文档。 |
| 普通 `*.md` | 不会自动启动内核。 |

同一文档的代码块共享内核状态；不同的 `*.cpp.md` 各有独立内核。试试 [Markdown 示例](examples/demo.cpp.md) 和 [Quarto 示例](examples/demo.qmd)。从上到下执行，第二块应显示 `42`。用 `:MoltenInfo` 查看状态，用 `:MoltenRestart` 清空内核状态后重跑。

## 在 Windows 上复现

需要 Neovim、Git for Windows、Conda、Quarto CLI、Tree-sitter CLI 和 C 编译器。原环境用 Neovim 0.12.5、Quarto 1.11.9 和本机 MSVC/Windows SDK 头文件。首次安装插件和 parser 需要联网。

在仓库根目录打开 PowerShell：

```powershell
$repo = (Get-Location).Path
$prefix = Join-Path $env:LOCALAPPDATA 'nvim-cpp-md-env'
conda env create --prefix $prefix --file "$repo/environment.yml"
$env:NVIM_CPP_MD_PYTHON = "$prefix/python.exe"
& $env:NVIM_CPP_MD_PYTHON "$repo/scripts/register_kernel.py"
```

如果 `quarto.exe` 不在 PATH，把其所在目录设置为 `$env:NVIM_CPP_MD_QUARTO_BIN`。如果 Tree-sitter 通过 npm 安装，把实际含有 `tree-sitter.exe` 的目录加入当前 PowerShell 的 PATH，而不是只依赖 npm shim。

先用独立 profile 验证，不覆盖原有 `nvim` 配置。若 `nvim` 不在 PATH，把下列命令中的 `nvim` 换成 `nvim.exe` 的实际路径。

```powershell
$env:NVIM_APPNAME = 'nvim-cpp-md'
$init = "$repo/nvim/init.lua"
nvim --headless -u $init -i NONE -n -c 'lua require("nvim-treesitter").install({"markdown","markdown_inline","cpp"}):wait(120000)' -c 'qa!'
nvim --headless -u $init -i NONE -n -c 'UpdateRemotePlugins' -c 'qa!'
nvim -u $init "$repo/examples/demo.cpp.md"
```

如果要合并到现有 lazy.nvim 配置，参见[文件地图与维护说明](docs/maintenance.md)。不要覆盖现有的 `init.lua` 或完整 lockfile。

## 验证与参考

- [复验命令、已知问题与排障](docs/maintenance.md)
- [Windows 安装笔记](docs/windows-notes.md)
- [给 ChatGPT / 维护助手的上下文](AGENTS.md)：共享本仓库时，可让对方先读 `README.md`、`AGENTS.md` 和 `docs/maintenance.md`，再查对应配置。仓库为私有时，需要在 GitHub 连接器中授予读取权限，或按需上传选定文件；仅发送链接不会授予权限。

**已知限制：** Windows 原生 xeus-cpp 已验证基础 C++ 执行，但本机测试 `std::vector` 时遇到 MSVC JIT 缺失符号。见 [xeus-cpp #144](https://github.com/compiler-research/xeus-cpp/issues/144)。

本仓库的配置、脚本和示例采用 [MITNC-1.0](LICENSE)；上游依赖仍按各自许可证发布。
