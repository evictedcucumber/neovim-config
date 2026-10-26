# My Neovim Configuration

Requires Neovim 0.12+ (uses the built-in `vim.pack` plugin manager and
`vim.lsp.config`/`vim.lsp.enable`). Plugins are installed automatically on
first start and pinned in `nvim-pack-lock.json`; update with
`:lua vim.pack.update()`.

## Layout

| Path                      | Purpose                                                       |
| ------------------------- | ------------------------------------------------------------- |
| `init.lua`                | Loads the modules below, in order                             |
| `lua/me/core/`            | Globals, options, keymaps, autocmds                           |
| `lua/me/pack.lua`         | Small wrapper around `vim.pack.add`                           |
| `lua/me/plugins/`         | One file per plugin, loaded by `plugins/init.lua`             |
| `lua/me/plugins/lang/`    | Language-specific plugins (markdown/obsidian, rust, ledger)   |
| `lua/me/ui/`              | Statusline and the shared dracula palette helper              |
| `lua/me/lsp/`             | Diagnostics, LspAttach keymaps, progress, server list         |
| `lua/me/latex.lua`        | latexmk build/view/clean tool (attached from `after/ftplugin/`) |
| `lua/me/ledger.lua`       | hledger check diagnostics on open/save (attached from `after/ftplugin/`) |
| `lsp/`                    | Language server configs, copied from nvim-lspconfig           |
| `after/ftdetect/`         | Extra filetype detection                                      |
| `after/ftplugin/`         | Filetype-local settings and buffer-local maps                 |

## Load order

There is no `plugin/` directory: `init.lua` requires everything explicitly.
`lua/me/plugins/init.lua` lists the plugins in dependency order (colourscheme
first, snacks before conform's toggles, blink and nvim-dap before rustaceanvim), so reorder
there rather than relying on file-name sorting. LSP setup loads last.

## External tools

Language servers and formatters are expected on `$PATH`; anything missing is
skipped (see `:checkhealth vim.lsp` / `:LspLog`).

- LSP: `lua-language-server`, `bash-language-server`, `pyright`,
  `yaml-language-server`, `ansible-language-server`, `nixd`, `taplo`,
  `marksman`, `hyprls`, `autotools-language-server`,
  `powershell-editor-services`, `rust-analyzer`, `texlab`,
  `hledger-lsp` (hledger journals; e.g. from a ledger's dev shell)
- Debugging: `codelldb` (from vscode-lldb, for rustaceanvim via nvim-dap)
- Formatters: `stylua`, `ruff`, `prettierd`, `yamlfix`, `rustfmt`, `mbake`,
  `alejandra`, `hledger-fmt` (hledger journals; e.g. from a ledger's dev shell)
- Other: `rg`, `fd`, `tree-sitter` CLI (for parser builds)

## Keymaps

Leader is `<Space>`; press it to see everything via which-key.

| Prefix      | Group                                                           |
| ----------- | --------------------------------------------------------------- |
| `<leader>s` | Search: files, grep, word, help, keymaps, buffers, diagnostics, recent, undo, symbols, resume |
| `<leader>g` | Git: status, log, diff overlay                                  |
| `<leader>c` | Code: actions, codelens                                         |
| `<leader>u` | Toggles: inlay hints, diagnostics, format on save (global/buffer) |
| `g{d,D,y,I,r}` | LSP definition / declaration / type definition / implementation / references |
