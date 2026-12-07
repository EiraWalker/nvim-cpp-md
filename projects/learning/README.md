# `D:/code/learning` Neovim 项目配置

从 `D:/code/learning` 根目录归档这四个文件。没有复制 `src/`、`build/`、`bin/` 或运行数据。

| 文件 | 用途 |
| --- | --- |
| [`.nvim.lua`](.nvim.lua) | `exrc` 入口。为 `src/*.cpp` 绑定 `<F5>`，先保存再在底部终端运行构建脚本。 |
| [`.nvim/lsp/clangd.lua`](.nvim/lsp/clangd.lua) | 当项目根匹配且 Neovim data 目录下有 clangd 23.1.0 时，优先使用该版本；其他情况调用通用 clangd。 |
| [`.clangd`](.clangd) | 与构建对齐的 MSVC、Windows SDK、C++20 参数。关闭该项目的标准库预索引，不关闭诊断。 |
| [`build.ps1`](build.ps1) | `<F5>` 的依赖；初始化 x64 MSVC，编译并运行当前练习，启用 AddressSanitizer。 |

这些文件不是可直接复用的项目模板。里面保留原机的 PowerShell、MSVC 和 Windows SDK 路径。复制到另一台机器前检查这些路径，并确认隔离 profile 下是否安装了专用 clangd。仅将已审阅的文件放在目标学习项目根目录；不要从 README 位置直接运行 `build.ps1`。Neovim 会分别检查 `.nvim.lua` 和 `.nvim/lsp/clangd.lua` 的信任；审阅后从自己的交互会话打开各文件，再决定是否执行 `:trust`。
