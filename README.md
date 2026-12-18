# NeoVim Settings

My neovim configrations

## Pre Required

### Language / Tools

- languages
  - golang
  - node
  - python
- tools
  - graphviz

## Setup

### In terminal

```console
./scripts/setup.sh
```

### In neovim

```vim
:Lazy restore
:UpdateTools
:Copilot setup
```

## Check

Load this config in headless Neovim and report startup errors and attached LSP clients.

```console
./scripts/check.sh [file ...]
```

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

## Tips

### .luarc.json

adds below config to your `.luarc.json` to disable annoying diagnostics.

```json
{
  "diagnostics.disable": ["missing-fields"]
}
```
