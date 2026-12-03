; Moxy on the C grammar. Moxy's own words (match, defer, Result, Ok, ...) parse
; as identifiers or type names there, so they are picked out by text at the end
; of this file, where they override the general captures above them.

(identifier) @variable

((identifier) @constant
  (#match? @constant "^_*[A-Z][A-Z\\d_]*$"))

[
  "const"
  "enum"
  "extern"
  "inline"
  "sizeof"
  "static"
  "struct"
  "typedef"
  "union"
  "volatile"
  (storage_class_specifier)
  (type_qualifier)
] @keyword

[
  "break"
  "case"
  "continue"
  "default"
  "do"
  "else"
  "for"
  "goto"
  "if"
  "return"
  "switch"
  "while"
] @keyword.control

[
  "#define"
  "#elif"
  "#else"
  "#endif"
  "#if"
  "#ifdef"
  "#ifndef"
  "#include"
  (preproc_directive)
] @keyword.preproc @preproc

[
  "="
  "+="
  "-="
  "*="
  "/="
  "%="
  "&="
  "|="
  "^="
  "<<="
  ">>="
  "++"
  "--"
  "+"
  "-"
  "*"
  "/"
  "%"
  "~"
  "&"
  "|"
  "^"
  "<<"
  ">>"
  "!"
  "&&"
  "||"
  "=="
  "!="
  "<"
  ">"
  "<="
  ">="
  "->"
  "?"
  ":"
] @operator

[
  "."
  ";"
  ","
] @punctuation.delimiter

[
  "{"
  "}"
  "("
  ")"
  "["
  "]"
] @punctuation.bracket

[
  (string_literal)
  (system_lib_string)
  (char_literal)
] @string

(escape_sequence) @string.escape

(comment) @comment

(number_literal) @number

[
  (true)
  (false)
] @boolean

(null) @constant.builtin

(field_identifier) @property

(statement_identifier) @label

[
  (type_identifier)
  (primitive_type)
  (sized_type_specifier)
] @type

(call_expression
  function: (identifier) @function)

(call_expression
  function: (field_expression
    field: (field_identifier) @function))

(function_declarator
  declarator: (identifier) @function)

(preproc_function_def
  name: (identifier) @function.special)

; Moxy

((identifier) @keyword.control
  (#any-of? @keyword.control "match" "defer" "await" "in" "parallel" "spawn"))

((identifier) @keyword
  (#any-of? @keyword "namespace" "using" "impl" "interface" "actor" "async" "fn"
    "ref" "weak" "unowned" "strong" "dyn" "self"))

((type_identifier) @keyword.control
  (#any-of? @keyword.control "match" "defer" "await" "parallel" "spawn"))

((type_identifier) @keyword
  (#any-of? @keyword "ref" "weak" "unowned" "strong" "namespace" "actor" "impl" "interface"))

((type_identifier) @type.builtin
  (#any-of? @type.builtin "string" "Result" "Future" "map"))

((identifier) @type.builtin
  (#any-of? @type.builtin "string" "Result" "Future" "map"))

((identifier) @constructor
  (#any-of? @constructor "Ok" "Err" "Some" "None"))

((identifier) @constant.builtin
  (#eq? @constant.builtin "null"))

(call_expression
  function: (identifier) @function.builtin
  (#any-of? @function.builtin "print" "assert" "panic" "eprintln" "readln" "todo" "unreachable"))
