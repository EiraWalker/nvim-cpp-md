# Maintenance notes for assistants

- Start with [README.md](README.md), then [the file map and troubleshooting notes](docs/maintenance.md). These files describe the repository, not the current state of another machine.
- Do not assume that `nvim` is on PATH or that installing a package starts a kernel. Read the active config and data roots and test the executable that the user actually runs.
- Keep `*.cpp.md` as Markdown. Opening a file starts its own kernel but must not execute its code. Plain `.md` must not start a kernel. `.qmd` uses Quarto's filetype and separate preview execution.
- Preserve existing Neovim preferences, Jupyter kernels, and other Conda environments. Test configuration changes in an isolated profile before proposing changes to a live editor.
- Treat `jupyter/xcpp20/kernel.json` as a reference snapshot, not a portable installation file. The registration script derives paths from the installed Conda package.
- Do not add machine logs, unrelated editor configuration, tokens, notebooks with private content, or generated HTML to Git. Distinguish observed results, known upstream issues, and untested claims in answers.
