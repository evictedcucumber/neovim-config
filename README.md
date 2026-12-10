# My Neovim Configuration

Requires Neovim 0.12+. Leader is `<Space>`; press it to see every keymap via
which-key.

## Features

- Plugins managed by `vim.pack` and pinned in `nvim-pack-lock.json`
- Native `vim.lsp` server configs
- Format on save via conform, for trusted projects
- LaTeX (`latexmk`) and hledger integrations; project code runs only after a
  `vim.secure` trust prompt

## Install

Clone into `~/.config/nvim` and start Neovim; the first start installs the
plugins from `nvim-pack-lock.json`. Update them with `:lua vim.pack.update()`.

## External tools

Language servers, formatters and other tools are optional and picked up from
`$PATH`; `:checkhealth vim.lsp` shows which servers are missing.
