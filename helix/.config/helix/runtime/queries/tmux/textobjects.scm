; Based on queries/textobjects.scm from Freed-Wu/tree-sitter-tmux
; (rev aefc10952f29591208623f8c5e28885fcdbc1379), using Helix's
; `.inside` / `.around` capture suffixes.

(comment
  (body) @comment.inside) @comment.around

(if_statement
  (body) @conditional.inside) @conditional.around
