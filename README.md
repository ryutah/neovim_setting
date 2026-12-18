# Neovim Settings

My Neovim configuration, written in Lua and managed with [lazy.nvim](https://github.com/folke/lazy.nvim).

- Neovim 0.12+ (uses `vim.lsp.config` / `vim.lsp.enable`)
- Mainly used on WSL2 (the color scheme follows the Windows light/dark theme)

## Prerequisites

- Neovim 0.12+, git, curl
- A C compiler and [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) (nvim-treesitter `main` branch compiles parsers locally)
- [fzf](https://github.com/junegunn/fzf), [ripgrep](https://github.com/BurntSushi/ripgrep), ctags (used by fzf-lua)
- Languages / runtimes
  - Go
  - Node.js (npm)
  - Python
  - Rust (cargo, for `:UpdateTools`)
  - Deno (to build peek.nvim)
  - Java and Graphviz (for PlantUML)
- Optional
  - [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (`claude`) for codecompanion.nvim

LSP servers, formatters, linters and debug adapters are installed automatically by mason.nvim (see `lua/configs/mason.lua` and `lua/lsp/servers.lua`).

## Setup

### In terminal

```console
./scripts/setup.sh
```

This links this repository to `~/.config/nvim` (or `$XDG_CONFIG_HOME/$NVIM_APPNAME`) and links the tool configs in `configs/home/` to your home directory.

### In Neovim

Plugins and mason packages are installed on the first start. Then run:

```vim
" install plugins at the versions in lazy-lock.json
:Lazy restore
" install other tools (plantuml, gotests, tree-sitter-cli, swagger-ui-watcher)
:UpdateTools
:Copilot setup
```

## Plugin Updates

`lazy-lock.json` is committed to pin plugin versions.

```vim
:Lazy update
```

Commit `lazy-lock.json` after updating. If an update breaks something, restore the previous versions:

```console
git checkout <commit> -- lazy-lock.json
```

```vim
:Lazy restore
```

## Check

Load this config in headless Neovim and report startup errors and attached LSP clients.

```console
./scripts/check.sh [file ...]
```

## AI Agents

### codecompanion.nvim (Claude Code)

`:CodeCompanionChat` uses Claude Code via [claude-agent-acp](https://github.com/zed-industries/claude-agent-acp) (installed by mason), and `:CodeCompanionCLI` runs the `claude` CLI in a terminal buffer.

Authentication uses the login state of the `claude` CLI. To use an OAuth token instead, set it in your environment:

```sh
# issued by `claude setup-token`
export CLAUDE_CODE_OAUTH_TOKEN=...
```

### Working on this repository with AI agents

See [AGENTS.md](./AGENTS.md) for the repository layout, conventions and how to verify changes. Skills for common tasks (adding an LSP / plugin, troubleshooting) are in `.claude/skills/`, and are also loaded by Antigravity via `.agents/skills.json`.

## Other Configurations

### Golang Remote Debug Config

For debug remote golang app (like docker container application), change some configs for project.

```sh
# port number for dlv debugger.
export GO_DEBUG_DELVE_PORT=38697
# absolute path of project root
export GO_DEBUG_PROJECT_ROOT_DIR=$(pwd)
# absolute path of project root path on remote server.
export GO_DEBUG_SUBSTITUTE_PATH=/app
```

### Python Debug Config

The Python interpreter for debugging is selected in this order: `./venv/bin/python`, `./.venv/bin/python`, then `$PYTHON3_PATH`.

## Tips

### .luarc.json

adds below config to your `.luarc.json` to disable annoying diagnostics.

```json
{
  "diagnostics.disable": ["missing-fields"]
}
```
