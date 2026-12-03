// moxy.tmLanguage, the plist form of vscode/syntaxes/moxy.json that Sublime Text and
// other TextMate editors read.  Run: bun sublime/generate.ts [--check]
import { join } from "node:path";

type Value = string | number | boolean | Value[] | { [key: string]: Value };

const dir = import.meta.dir;
const source = join(dir, "..", "vscode", "syntaxes", "moxy.json");
const target = join(dir, "moxy.tmLanguage");

const escape = (s: string): string =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

function plist(v: Value, pad: string): string {
  if (typeof v === "string") return `${pad}<string>${escape(v)}</string>\n`;
  if (typeof v === "number") {
    const tag = Number.isInteger(v) ? "integer" : "real";
    return `${pad}<${tag}>${v}</${tag}>\n`;
  }
  if (typeof v === "boolean") return `${pad}<${v}/>\n`;
  if (Array.isArray(v)) return `${pad}<array>\n${v.map((x) => plist(x, pad + "  ")).join("")}${pad}</array>\n`;
  const keys = Object.keys(v).filter((k) => !k.startsWith("$"));
  const body = keys.map((k) => `${pad}  <key>${escape(k)}</key>\n${plist(v[k], pad + "  ")}`).join("");
  return `${pad}<dict>\n${body}${pad}</dict>\n`;
}

const grammar = (await Bun.file(source).json()) as Value;
const out =
  '<?xml version="1.0" encoding="UTF-8"?>\n' +
  '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n' +
  "<!-- generated from vscode/syntaxes/moxy.json by sublime/generate.ts; edit that file -->\n" +
  '<plist version="1.0">\n' +
  plist(grammar, "") +
  "</plist>\n";

if (process.argv.includes("--check")) {
  const current = await Bun.file(target).text().catch(() => "");
  if (current !== out) {
    console.error("sublime/moxy.tmLanguage is stale: run bun sublime/generate.ts");
    process.exit(1);
  }
  console.log("sublime/moxy.tmLanguage is up to date");
} else {
  await Bun.write(target, out);
  console.log(`wrote ${target}`);
}
