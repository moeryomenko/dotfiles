; Based on queries/highlights.scm from Freed-Wu/tree-sitter-tmux
; (rev aefc10952f29591208623f8c5e28885fcdbc1379). Helix uses `#not-match?`
; instead of Neovim's `#not-lua-match?`.

(comment) @comment

(string) @string

(path) @string.special.path

(int) @number

[
  (option)
  (name)
] @variable

(command_line_option) @variable.builtin

((option) @variable.builtin
  (#not-match? @variable.builtin "^@"))

[
  (if_keyword)
  (elif_keyword)
  (else_keyword)
  (endif_keyword)
] @keyword.conditional

[
  (hidden_keyword)
  (command)
] @keyword

(source_file_directive
  (command) @keyword.import)

(hook_name) @property

"=" @operator

";" @punctuation.delimiter

[
  "{"
  "}"
  "["
  "]"
] @punctuation.bracket
