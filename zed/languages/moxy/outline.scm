(struct_specifier
  "struct" @context
  name: (_) @name) @item

(union_specifier
  "union" @context
  name: (_) @name) @item

(enum_specifier
  "enum" @context
  name: (_) @name) @item

(type_definition
  "typedef" @context
  declarator: (_) @name) @item

(declaration
  type: (_) @context
  declarator: (function_declarator
    declarator: (_) @name
    parameters: (parameter_list
      "(" @context
      ")" @context))) @item

(function_definition
  type: (_) @context
  declarator: (function_declarator
    declarator: (_) @name
    parameters: (parameter_list
      "(" @context
      ")" @context))) @item

(preproc_def
  "#define" @context
  name: (_) @name) @item
