; inherits: c

; Moxy's own words parse as identifiers or type names in the C grammar. These
; come after C's patterns so they win (Helix 25.07 and later: the last match
; takes precedence).

((identifier) @keyword.control
  (#any-of? @keyword.control "match" "defer" "await" "in" "parallel" "spawn"))

((type_identifier) @keyword.control
  (#any-of? @keyword.control "match" "defer" "await" "parallel" "spawn"))

((identifier) @keyword
  (#any-of? @keyword "namespace" "using" "impl" "interface" "actor" "async" "fn" "dyn"))

((identifier) @keyword.storage.modifier
  (#any-of? @keyword.storage.modifier "ref" "weak" "unowned" "strong"))

((type_identifier) @keyword.storage.modifier
  (#any-of? @keyword.storage.modifier "ref" "weak" "unowned" "strong"))

((type_identifier) @keyword
  (#any-of? @keyword "namespace" "actor" "impl" "interface"))

((type_identifier) @type.builtin
  (#any-of? @type.builtin "string" "Result" "Future" "map"))

((identifier) @type.builtin
  (#any-of? @type.builtin "string" "Result" "Future" "map"))

((identifier) @constructor
  (#any-of? @constructor "Ok" "Err" "Some" "None"))

((identifier) @constant.builtin
  (#eq? @constant.builtin "null"))

((identifier) @variable.builtin
  (#eq? @variable.builtin "self"))

(call_expression
  function: (identifier) @function.builtin
  (#any-of? @function.builtin "print" "assert" "panic" "eprintln" "readln" "todo" "unreachable"))
