; Shell fragments in tmux commands (run-shell, if-shell, bind-key, ...) are
; highlighted with the bash grammar. The tmuxf format-string injections from
; upstream are omitted because Helix has no tmuxf grammar.

((shell) @injection.content
  (#set! injection.language "bash"))
