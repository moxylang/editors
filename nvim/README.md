# Moxy for Neovim

Filetype detection, a Vim syntax file (no Tree-sitter needed) and `moxylsp` setup for `.mxy` and `.mxys` files.

- `ftdetect/` sets the filetype for `*.mxy` and `*.mxys`; `ftplugin/` sets comments and indentation.
- `syntax/moxy.vim` highlights C plus Moxy keywords, `Result` / `Ok` / `Err`, `Type::Variant`, `=>`, and string interpolation. Code inside `\(...)` is highlighted as code.
- `lua/moxy` registers the language server with Neovim's built-in client (0.11+) or with nvim-lspconfig on older versions, and turns on inlay hints for `auto`.

## Install

Put `moxy` and `moxylsp` on your `PATH`. `moxylsp` ships with the compiler: the release archives, `install.sh`, Homebrew and `make install` all install it beside `moxy` (see [github.com/moxylang/moxy](https://github.com/moxylang/moxy#install)).

The plugin is the `nvim/` directory of [moxylang/editors](https://github.com/moxylang/editors), so the plugin manager has to add that subdirectory to the runtime path.

lazy.nvim:

```lua
{
  "moxylang/editors",
  lazy = false,
  config = function(plugin)
    vim.opt.rtp:append(plugin.dir .. "/nvim")
    require("moxy").setup()
  end,
}
```

packer.nvim:

```lua
use({
  "moxylang/editors",
  rtp = "nvim",
  config = function()
    require("moxy").setup()
  end,
})
```

vim-plug:

```vim
Plug 'moxylang/editors', { 'rtp': 'nvim' }
" then, in Lua: require("moxy").setup()
```

A local checkout, as a native package:

```sh
git clone https://github.com/moxylang/editors.git ~/src/moxyeditors
mkdir -p ~/.local/share/nvim/site/pack/moxy/start
ln -s ~/src/moxyeditors/nvim ~/.local/share/nvim/site/pack/moxy/start/moxy
```

```lua
-- init.lua
require("moxy").setup()
```

`setup()` also registers the `.mxy` and `.mxys` filetypes, so detection works however late the directory joins the runtime path.

## Options

```lua
require("moxy").setup({
  cmd = { "moxylsp" },                     -- the server
  compiler = "moxy",                       -- the compiler it runs (MOXY_PATH)
  root_markers = { "moxy.yaml", ".git" },
  inlay_hints = true,
  server = {                               -- passed to vim.lsp.config / lspconfig
    on_attach = function(client, bufnr) end,
  },
})
```

Keys you probably want, if you don't have them already: `vim.lsp.buf.definition`, `vim.lsp.buf.references`, `vim.lsp.buf.rename`, `vim.lsp.buf.format`, `vim.lsp.buf.code_action` (quick fixes for the compiler's `help:` suggestions).

## Test

```sh
nvim --headless -u NONE -l test/run.lua
```
