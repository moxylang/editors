# Moxy editor support

Editor support for [Moxy](https://github.com/moxylang/moxy), a superset of C: syntax highlighting for `.mxy` files and `.mxys` scripts, and the configuration that connects each editor to `moxylsp`, the Moxy language server.

| Editor | Directory | Highlighting | Language server |
|---|---|---|---|
| VS Code (and VSCodium, Cursor) | [`vscode/`](vscode) | TextMate grammar | built-in client |
| Neovim | [`nvim/`](nvim) | Vim syntax file | built-in client (0.11+) or nvim-lspconfig |
| Zed | [`zed/`](zed) | Tree-sitter, C grammar plus Moxy queries | extension |
| Helix | [`helix/`](helix) | Tree-sitter, C grammar plus Moxy queries | `languages.toml` |
| Emacs | [`emacs/`](emacs) | `moxy-mode`, derived from `c-mode` | eglot |
| Sublime Text, TextMate | [`sublime/`](sublime) | TextMate grammar | LSP package |

## The language server

Every editor here starts `moxylsp` from your `PATH`, and `moxylsp` runs the `moxy` compiler (from `PATH`, or the one named by `MOXY_PATH`). It provides diagnostics with error codes, hover, completion, document symbols, go to definition, find references, rename, formatting (`moxy fmt`), inlay type hints for `auto`, and quick fixes for the compiler's `help:` suggestions.

`moxylsp` ships with the compiler. Any of these puts it beside `moxy`:

```sh
curl -fsSL https://github.com/moxylang/moxy/releases/latest/download/install.sh | sh
brew tap moxylang/moxy https://github.com/moxylang/moxy && brew install moxy
make install                      # in a checkout of moxylang/moxy
```

Releases before the one that started shipping it don't include `moxylsp`. Build it from source with the compiler you have:

```sh
git clone --recursive https://github.com/moxylang/moxy.git && cd moxy
make && make -C tools/moxylsp
cp build/moxy tools/moxylsp/moxylsp ~/.local/bin/
```

Check it with `command -v moxylsp`.

## VS Code

Download `moxy-<version>.vsix` from the [releases](https://github.com/moxylang/editors/releases) and install it:

```sh
code --install-extension moxy-0.1.0.vsix
```

or *Extensions: Install from VSIX...* in the command palette. From source, with [Bun](https://bun.sh):

```sh
cd vscode
bun install
bun run package
code --install-extension moxy-*.vsix
```

Settings (`moxy.server.path`, `moxy.compiler.path`, inlay hints, tracing) are in [vscode/README.md](vscode/README.md).

## Neovim

The plugin is the `nvim/` subdirectory, so tell the plugin manager to put that directory on the runtime path. lazy.nvim:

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
use({ "moxylang/editors", rtp = "nvim", config = function() require("moxy").setup() end })
```

Options and a native-package install are in [nvim/README.md](nvim/README.md).

## Zed

The extension isn't in Zed's registry yet. Install it as a dev extension: clone this repository, run *zed: install dev extension* from the command palette and pick the `zed/` directory. Zed builds it, which needs Rust installed through rustup.

It highlights with Zed's C grammar plus queries for Moxy's words, and starts `moxylsp` from the `PATH` of your project's shell. To use another binary:

```json
{ "lsp": { "moxylsp": { "binary": { "path": "/path/to/moxylsp" } } } }
```

## Helix

Append [helix/languages.toml](helix/languages.toml) to `~/.config/helix/languages.toml` and copy the queries:

```sh
cat helix/languages.toml >> ~/.config/helix/languages.toml
mkdir -p ~/.config/helix/runtime/queries
cp -r helix/queries/moxy ~/.config/helix/runtime/queries/
hx --health moxy
```

Moxy parses with Helix's C grammar, so there is nothing to fetch or build. The queries inherit C's and add Moxy's words after them, which needs Helix 25.07 or later (earlier versions gave the first matching pattern precedence, so the Moxy words lose to C's).

## Emacs

[emacs/moxy-mode.el](emacs/moxy-mode.el) is `c-mode` plus Moxy's keywords, opens `.mxy` and `.mxys` files, and registers `moxylsp` with eglot (Emacs 29+):

```elisp
(add-to-list 'load-path "/path/to/editors/emacs")
(require 'moxy-mode)
(add-hook 'moxy-mode-hook #'eglot-ensure)
```

or with `use-package` on Emacs 30:

```elisp
(use-package moxy-mode
  :vc (:url "https://github.com/moxylang/editors" :lisp-dir "emacs")
  :hook (moxy-mode . eglot-ensure))
```

`moxy-lsp-command` and `moxy-indent-offset` are customizable.

## Sublime Text and other TextMate editors

[sublime/moxy.tmLanguage](sublime/moxy.tmLanguage) is the VS Code grammar in the plist form Sublime Text, TextMate and other TextMate-grammar editors read. For Sublime Text, copy the directory into your packages:

```sh
cp -r sublime "$HOME/Library/Application Support/Sublime Text/Packages/Moxy"   # macOS
cp -r sublime ~/.config/sublime-text/Packages/Moxy                               # Linux
```

For the language server, install the [LSP](https://packagecontrol.io/packages/LSP) package and add a client in *Preferences: LSP Settings*:

```json
{
  "clients": {
    "moxylsp": { "enabled": true, "command": ["moxylsp"], "selector": "source.moxy" }
  }
}
```

JetBrains IDEs can import the `vscode/` directory as a TextMate bundle (*Settings > Editor > TextMate Bundles*) for highlighting.

The grammar's source is `vscode/syntaxes/moxy.json`; after changing it, run `bun sublime/generate.ts` to regenerate the plist (CI fails when it is stale).

## Any other editor

Use a C mode for `.mxy` and `.mxys` files and connect the editor's LSP client to `moxylsp` over stdio, with language id `moxy`.

## Development and tests

```sh
cd vscode && bun install && bun run test && bun run check   # grammar scopes, type-check
nvim --headless -u NONE -l nvim/test/run.lua                 # filetype, syntax groups, setup
bun sublime/generate.ts --check                              # the plist matches the grammar
```

CI runs these, validates every JSON and TOML file, checks that the Zed extension compiles to WebAssembly, and packages the `.vsix`. Pushing a `v*` tag builds the `.vsix` and attaches it to a GitHub release.

## Publishing

Releases attach the `.vsix` only. Publishing to the marketplaces is manual because it needs the maintainer's tokens:

- **VS Code Marketplace**: create the `moxylang` publisher at [marketplace.visualstudio.com/manage](https://marketplace.visualstudio.com/manage), make an Azure DevOps personal access token with the *Marketplace (Manage)* scope, then `cd vscode && bunx @vscode/vsce login moxylang` and `bunx @vscode/vsce publish --packagePath moxy-<version>.vsix`.
- **Open VSX** (VSCodium, Cursor): create a namespace and token at [open-vsx.org](https://open-vsx.org), then `bunx ovsx create-namespace moxylang -p <token>` once and `bunx ovsx publish moxy-<version>.vsix -p <token>`.
- **Zed**: open a pull request to [zed-industries/extensions](https://github.com/zed-industries/extensions) that adds this repository as a submodule with `path = "zed"` in `extensions.toml`.
- **Package Control** (Sublime Text): a pull request to [package_control_channel](https://github.com/wbond/package_control_channel); the package would need its own repository or a release asset, since Package Control installs a repository's root.

Bump `version` in `vscode/package.json` and `zed/extension.toml` together with the tag.

## License

MIT, as Moxy.
