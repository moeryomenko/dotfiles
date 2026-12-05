# Shell syntax and completion colors from the TUI palette guide.
set -l text d8dee9
set -l emphasis eceff4
set -l selection 434c5e
set -l muted 8793a7
set -l primary 88c0d0
set -l secondary 81a1c1
set -l value 8fbcbb

set -g fish_color_normal $text
set -g fish_color_command $primary
set -g fish_color_keyword $secondary
set -g fish_color_quote $value
set -g fish_color_redirection $text
set -g fish_color_end $text
set -g fish_color_option $secondary
set -g fish_color_error $emphasis --underline
set -g fish_color_param $text
set -g fish_color_comment $muted --italics
set -g fish_color_selection $emphasis --background=$selection
set -g fish_color_search_match $emphasis --background=$selection
set -g fish_color_operator $secondary
set -g fish_color_escape $secondary
set -g fish_color_autosuggestion $muted

set -g fish_pager_color_progress $text
set -g fish_pager_color_prefix $primary
set -g fish_pager_color_completion $text
set -g fish_pager_color_description $text
set -g fish_pager_color_selected_background --background=$selection
set -g fish_pager_color_selected_prefix $emphasis --bold
