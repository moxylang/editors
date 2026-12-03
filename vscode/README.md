# Moxy for VS Code

Syntax highlighting for `.mxy` and `.mxys` files and a client for `moxylsp`, the Moxy language server.

- TextMate grammar: C plus Moxy keywords (`match`, `defer`, `await`, `weak`, `ref struct`, `impl`, ...), `Result` / `Ok` / `Err`, `Type::Variant`, `=>` arms and lambdas, and string interpolation. Code inside `\(...)` is highlighted as code.
- Language configuration: comments, brackets, auto-closing pairs, indentation, `#if` folding.
- Language server features (from `moxylsp`): diagnostics, hover, completion, document symbols, go to definition, find references, rename, format document, inlay type hints for `auto`, and quick fixes for the compiler's mechanical `help:` suggestions.

## Install

You need the `moxy` compiler and the `moxylsp` server on your `PATH`, and this extension.

1. `moxylsp` ships with the compiler: the release archives, the Linux packages, `install.sh`, Homebrew (`brew install moxy`) and `make install` all put it beside `moxy`. See [github.com/moxylang/moxy](https://github.com/moxylang/moxy#install).

2. Install the extension from the `.vsix` attached to each [release of this repository](https://github.com/moxylang/editors/releases):

   ```sh
   code --install-extension moxy-0.1.0.vsix
   ```

   or use *Extensions: Install from VSIX...* in the command palette.

   To build it yourself instead (needs [Bun](https://bun.sh)):

   ```sh
   git clone https://github.com/moxylang/editors.git
   cd editors/vscode
   bun install
   bun run package            # builds, then: vsce package --no-dependencies
   code --install-extension moxy-*.vsix
   ```

The extension starts `moxylsp` from `PATH` when a Moxy file opens. If it isn't found you get an error with a shortcut to the setting.

## Settings

| Setting | Default | |
|---|---|---|
| `moxy.server.path` | `moxylsp` | the server executable |
| `moxy.compiler.path` | `moxy` | the compiler the server runs; passed to it as `MOXY_PATH` |
| `moxy.inlayHints.enabled` | `true` | show `: type` after `auto` declarations |
| `moxy.trace.server` | `off` | log the JSON-RPC traffic (`messages` or `verbose`) |

*Moxy: Restart Language Server* restarts the server, for example after rebuilding it.

## Development

```sh
bun install
bun run build        # bundles src/extension.ts into out/extension.js
bun run check        # type-check
bun run test         # tokenises sample code with the grammar and checks scopes
```

Press F5 in VS Code with this folder open to launch an Extension Development Host.
