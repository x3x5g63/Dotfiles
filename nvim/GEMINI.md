# Project Context: Neovim 0.12 Native Configuration

## Architecture & Non-Negotiable Constraints

- **Target Runtime**: Neovim **0.12+** (`LuaJIT` / Lua 5.1). Always prefer modern 0.12 native APIs (`vim.pack`, `vim.lsp.config` / `vim.lsp.enable`,
  `vim.hl.on_yank`, `vim._core.ui2`).
- **Plugin Management (`vim.pack`)**:
  - Plugins are managed natively via `vim.pack.add()` in `lua/plugins/` and pinned in `nvim-pack-lock.json`.
  - **NEVER** introduce `lazy.nvim`, `packer.nvim`, or `nvim-lspconfig` patterns.
- **LSP & Tooling Architecture**:
  - Per-server configs live in `lsp/<server>.lua` (13 servers) and are enabled via `vim.lsp.enable()` in `lua/config/lsp.lua`.
  - `gopls`, `golangci-lint`, `goimports`, `gofumpt`, `lua-language-server`, `rust-analyzer`, `oxfmt`, `oxlint`, `stylua`, `selene`, `yamlfmt`, `yamllint`, and
    `jsonlint` are system/Homebrew/`go install`-managed; do not add them to Mason's `ensure_installed`.
  - All formatters (`conform.lua`) and linters (`lint.lua`) use **project-first, `~/.config/nvim/` global fallback** config resolution.
- **Custom Native UI (Not Third-Party Plugins)**:
  - Statusline (`lua/config/statusline.lua`), tabline (`lua/config/tabline.lua`), `:PackUI`, and floating notifications (`lua/config/`) are custom built. Edit
    them directly rather than suggesting external UI plugins.
- **Custom Go Tooling**:
  - Go-specific features (benchmarks, coverage, `mockgen`, `gomodifytags`) reside in `lua/go/` and are loaded via `ftplugin/go.lua`, sharing utilities in
    `lua/go/util.lua`.

## Directory Map

- `init.lua`: Entry point (`basic` -> `config` -> `plugins`).
- `lua/basic/`: Core options, global keymaps, autocmds.
- `lua/config/`: Native LSP wiring, diagnostics, statusline, tabline, folding, `:PackUI`, `ui2` extensions.
- `lua/go/`: Custom Go IDE features.
- `lua/plugins/`: `vim.pack` specs and plugin setup (`conform.lua`, `lint.lua`, `blink.lua`, `fzf.lua`, etc.).
- `lsp/`: Standalone LSP server definitions returned as Lua tables.
- `snippets/`: VSCode-style JSON snippets consumed by `blink.cmp`.

## Code Style & Verification Commands

- **Lua Formatting (`stylua.toml`)**: 4 spaces, `column_width = 150`, `quote_style = "AutoPreferDouble"`.
  - Format: `stylua .` | Check: `stylua --check .`
- **Lua Linting (`selene.toml` & `.luarc.json`)**: `std = "lua51+nvim"`. Avoid unused variables (`unused_variable = "warn"`).
  - Verify: `selene lua/ lsp/ ftplugin/ init.lua`
- **Markdown / JSON / YAML**:
  - Format Markdown/JSON (`printWidth = 160` in `.oxfmtrc.json`): `oxfmt`
  - Lint Markdown (`.markdownlint.json`): `markdownlint README.md`
  - Format/Lint YAML (`.yamlfmt`, `.yamllint`): `yamlfmt` / `yamllint`
- **Headless Startup Smoke Test**:
  - After modifying startup or core Lua modules, verify clean load: `nvim --headless "+qa"`
- **Documentation Sync**:
  - When adding/changing keymaps, user commands, LSP servers, formatters, or linters, keep `README.md` in sync.
