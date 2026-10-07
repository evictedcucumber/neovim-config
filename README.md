# My Neovim Configuration

Requires Neovim 0.12+ (uses the built-in `vim.pack` plugin manager and
`vim.lsp.config`/`vim.lsp.enable`). Plugins are installed automatically on
first start and pinned in `nvim-pack-lock.json`; update with
`:lua vim.pack.update()`.

## Layout

| Path                     | Purpose                                                       |
| ------------------------ | ------------------------------------------------------------- |
| `init.lua`               | Loads the core modules in `lua/me/`                           |
| `lua/me/`                | Options, keymaps, autocmds, statusline, LSP setup             |
| `lua/pack/`              | Small wrapper around `vim.pack.add`                           |
| `plugin/`                | One file per plugin (auto-sourced at startup)                 |
| `plugin/filetype/`       | Filetype-specific plugins (markdown/obsidian, rust, hledger)  |
| `lsp/`                   | Language server configs, copied from nvim-lspconfig           |
| `after/ftdetect/`        | Extra filetype detection                                      |
| `after/ftplugin/`        | Filetype-local settings                                       |

## External tools

Language servers and formatters are expected on `$PATH`; anything missing is
skipped (see `:checkhealth vim.lsp` / `:LspLog`).

- LSP: `lua-language-server`, `bash-language-server`, `pyright`,
  `yaml-language-server`, `ansible-language-server`, `nixd`, `taplo`,
  `marksman`, `hyprls`, `autotools-language-server`,
  `powershell-editor-services`, `rust-analyzer`
- Formatters: `stylua`, `ruff`, `prettierd`, `yamlfix`, `rustfmt`, `bake`,
  `alejandra`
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
