// Compiles each Tree-sitter query against the C grammar, so a node or token the
// grammar doesn't have fails here instead of silently turning highlighting off in
// the editor.  cargo run --release -- ../../zed/languages/moxy/*.scm ...
use std::{env, fs, process};
use tree_sitter::{Language, Query};

fn main() {
  let lang: Language = tree_sitter_c::LANGUAGE.into();
  let mut failed = 0;
  for path in env::args().skip(1) {
    let text = fs::read_to_string(&path).unwrap_or_else(|e| panic!("{path}: {e}"));
    // Helix splices the parent's patterns in for this line; check only ours
    let own: Vec<&str> = text
      .lines()
      .filter(|l| !l.trim_start().starts_with("; inherits"))
      .collect();
    match Query::new(&lang, &own.join("\n")) {
      Ok(q) => println!("ok {path} ({} patterns)", q.pattern_count()),
      Err(e) => {
        failed += 1;
        println!("FAIL {path}: {e}");
      }
    }
  }
  process::exit(failed);
}
