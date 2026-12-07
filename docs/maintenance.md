# 文件地图与维护说明

## 文件地图

| 路径 | 作用 |
| --- | --- |
| `nvim/init.lua` | 独立 Neovim profile 入口，不是原用户的完整配置。 |
| `nvim/lua/plugins/molten.lua` | Python provider、remote-plugin manifest 和 Molten 输出。 |
| `nvim/lua/plugins/quarto.lua` | Quarto CLI、Otter、Molten runner 与内核启动保护。 |
| `nvim/plugin/cpp-notebook.lua` | 识别 `*.cpp.md`、按 buffer 自动启动内核、绑定 `\rc`。 |
| `nvim/lua/plugins/aerial.lua` 和 `nvim/lua/config/aerial_lsp_empty.lua` | 保留原环境的大纲配置，避免把 Markdown/Quarto 大纲请求发给 Otter LSP。后者是 Aerial 配置引用的模块。 |
| `nvim/lazy-lock.json` | 相关插件的已验证提交。省略无关插件。 |
| `environment.yml` | Conda 环境和 Python 依赖版本。 |
| `jupyter/xcpp20/kernel.json` | 原安装的 kernelspec 快照。含原机器盘符，不应直接复制到其他机器。 |
| `scripts/register_kernel.py` | 读取 Conda 中的 kernelspec 模板，生成指向本机二进制的用户 kernelspec。不覆盖不同内容的同名文件。 |
| `examples/`、`tests/verify.lua` | 可运行示例、普通 Markdown 对照和实际 Neovim 验收脚本。 |

## 合并到现有 lazy.nvim 配置

1. 从实际运行的 Neovim 执行 `:echo stdpath('config')`，确认配置根目录。
2. 按现有 lazy.nvim 布局引入 `molten.lua` 和 `quarto.lua`。把 `cpp-notebook.lua` 放进配置根目录的 `plugin/`。已使用 Aerial 时，仅合并 `markdown` 和 `quarto` 的 backend 规则。
3. 设置 `NVIM_CPP_MD_PYTHON`；如 Quarto CLI 不在 PATH，再设置 `NVIM_CPP_MD_QUARTO_BIN`。
4. 确保存在 `markdown`、`markdown_inline` 和 `cpp` parsers。运行 `:UpdateRemotePlugins` 后重新打开 Neovim。

安装前先备份相同名称的配置文件和 kernelspec。移除本功能时，只撤销所引入的文件或配置项。不要删除其他 Jupyter 内核或 Conda 环境。

## 复验

先完成 [README](../README.md) 的独立 profile 安装。在同一个 PowerShell 中运行：

```powershell
nvim --headless -u $init -i NONE -n "$repo/examples/demo.cpp.md" -c "luafile $repo/tests/verify.lua" -c 'cquit 98'
& $env:NVIM_CPP_MD_PYTHON "$repo/scripts/register_kernel.py" --check
```

脚本检查 `.cpp.md` 自动启动但不运行代码、普通 `.md` 不启动、第二个 `.cpp.md` 获得独立内核，以及两种文档的实际 Molten 输出。预览另测：打开 `examples/demo.qmd`，运行 `:QuartoPreview --no-browser`，在 CLI 显示的本机地址检查 `QUARTO_CPP_OK=42`，然后运行 `:QuartoClosePreview`。

## 排障顺序

- **找不到 `MoltenInit`**：运行 `:UpdateRemotePlugins`。确认输出注册了 `molten`，然后重开 Neovim。若注册失败，检查 `:checkhealth vim.provider` 和 `:echo g:python3_host_prog`。
- **找不到 `xcpp20`**：用 Conda 环境的 Python 运行 `scripts/register_kernel.py --check`。正常时 `:MoltenInfo` 也会列出它。
- **识别不出代码块**：确认 `.cpp.md` 的 `:set filetype?` 返回 `markdown`。`.qmd` 应返回 `quarto`。检查围栏名称与 parser 是否加载，详见 [Windows 笔记](windows-notes.md)。
- **Quarto 预览报 `/s: No such file or directory`**：在 PowerShell 启动 Neovim，或只在当前测试进程设置 `SHELL` 为 `COMSPEC`，不要修改全局 shell。
- **C++ 返回 MSVC JIT 符号错误**：先用 `<cstdio>` 示例确认 pipeline，再用最小程序测试具体标准库功能。普通编译器能编译，不代表 xeus-cpp 的解释器能执行。

## 上游参考

- [Molten README](https://github.com/benlubas/molten-nvim) · [Windows 指南](https://github.com/benlubas/molten-nvim/blob/v1.9.2/docs/Windows.md)
- [xeus-cpp](https://github.com/compiler-research/xeus-cpp) · [Windows JIT issue #144](https://github.com/compiler-research/xeus-cpp/issues/144)
- [quarto-nvim](https://github.com/quarto-dev/quarto-nvim) · [Otter](https://github.com/jmbuhr/otter.nvim) · [Quarto CLI](https://github.com/quarto-dev/quarto-cli)
