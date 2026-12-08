# My Neovim Configuration

Requires Neovim 0.12+. Plugins install on first start and are pinned in
`nvim-pack-lock.json`; update with `:lua vim.pack.update()`.

Leader is `<Space>`; press it to see every keymap via which-key.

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
  `alejandra`, `treefmt` or `tex-fmt` (LaTeX), `hledger-fmt` (hledger
  journals; e.g. from a ledger's dev shell)
- Other: `rg`, `fd`, `tree-sitter` CLI (for parser builds), `latexmk` (LaTeX
  builds), `hledger` (journal checks)
