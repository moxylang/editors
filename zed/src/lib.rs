// Starts moxylsp for Moxy files. The server comes with the compiler (release
// archive, Homebrew or `make install`), so it is looked up on the PATH of the
// project's shell; `lsp.moxylsp.binary` in Zed's settings overrides it.
use zed_extension_api::{self as zed, settings::LspSettings, LanguageServerId, Result, Worktree};

struct Moxy;

impl zed::Extension for Moxy {
  fn new() -> Self {
    Moxy
  }

  fn language_server_command(
    &mut self,
    _id: &LanguageServerId,
    worktree: &Worktree,
  ) -> Result<zed::Command> {
    let binary = LspSettings::for_worktree("moxylsp", worktree)
      .ok()
      .and_then(|s| s.binary);
    let args = binary
      .as_ref()
      .and_then(|b| b.arguments.clone())
      .unwrap_or_default();
    let command = match binary.and_then(|b| b.path) {
      Some(path) => path,
      None => worktree.which("moxylsp").ok_or(
        "moxylsp is not on your PATH. It ships with moxy (release archive, Homebrew or make install); \
         or set lsp.moxylsp.binary.path in Zed's settings",
      )?,
    };
    Ok(zed::Command {
      command,
      args,
      env: worktree.shell_env(),
    })
  }
}

zed::register_extension!(Moxy);
