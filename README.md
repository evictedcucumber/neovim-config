# My Neovim Configuration

A small Neovim config built on Neovim's own plugin manager (`vim.pack`), LSP
client and completion.

- Two plugins: a Dracula colour scheme, and nvim-treesitter for parsers,
  highlighting, folds and indent.
- LSP with completion, inlay hints and diagnostics for Lua, Nix, TOML, JSON,
  YAML, HTML, Python, Rust, justfiles, Markdown, shell and hledger journals.
- `<leader>f` formats the file with the LSP, or with `formatprg` when no LSP
  formats it, or else trims trailing whitespace and blank lines and converts
  line endings to the OS default (CRLF on Windows, LF elsewhere); `gq`
  formats a range where the formatter supports one.
- `<leader>ts` toggles a floating scratch buffer, kept until Neovim exits, and
  `<leader>tt` a floating terminal that keeps running while hidden (`<C-q>`
  hides it from terminal mode).
- No undo, swap, backup or history for secret files (`/tmp`, `*.gpg`, `.env`,
  `~/.ssh`, and similar).

## Requirements

- Neovim 0.12 or later, and `git`
- Language servers, each skipped when missing:
  - `lua-language-server` for Lua
  - `nixd` with `alejandra` for Nix
  - `tombi` for TOML
  - `vscode-json-language-server` and `vscode-html-language-server` (from
    `vscode-langservers-extracted`) for JSON and HTML
  - `yaml-language-server` for YAML
  - `ruff` and `ty` for Python
  - `rust-analyzer` with `cargo`, `rustfmt` and `clippy` for Rust
  - `just-lsp` with `just` for justfiles
  - `rumdl` for Markdown
  - `bash-language-server` with `shellcheck` and `shfmt` for shell
  - `hledger-lsp` with `hledger-fmt` for hledger journals
- The `tree-sitter` CLI and a C compiler, to install parsers
- `rg` (ripgrep), for `:grep`
- `stylua`, for formatting Lua
- A Nerd Font, for the diagnostic signs
- A clipboard tool: `wl-clipboard` or `xclip` on Linux, and `win32yank.exe` or
  the Windows `clip.exe` on WSL. Windows works without one.

## Install

```bash
git clone https://github.com/evictedcucumber/neovim-config ~/.config/nvim
nvim
```

The first start installs the plugins and the parser for each filetype you open.

## Development

`nix develop` gives a shell with `just` and the language servers and formatters
for this repo's own files. `just --list` shows the recipes: `just fmt` formats
the files and `just check` checks them.

## Using the language servers in a project

Neovim starts each language server it finds on `PATH`, so a project can supply
them through its dev shell instead of a global install. Add the packages for the
project's languages to the dev shell in its `flake.nix`:

```nix
devShells.x86_64-linux.default = pkgs.mkShell {
  packages = with pkgs; [
    # Lua
    lua-language-server
    stylua
    # Nix
    nixd
    alejandra
    # TOML
    tombi
    # JSON and HTML
    vscode-langservers-extracted
    # YAML
    yaml-language-server
    # Python
    ruff
    ty
    # Rust: usually the project's own toolchain
    rust-analyzer
    cargo
    rustc
    rustfmt
    clippy
    # justfiles
    just-lsp
    just
    # Markdown
    rumdl
    # Shell
    bash-language-server
    shellcheck
    shfmt
    # hledger journals
    hledger-lsp
    hledger-fmt
  ];
};
```

With `use flake` in the project's `.envrc` and Neovim started from a direnv
shell, the servers start when you open the project's files.
