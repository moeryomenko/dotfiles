#!/usr/bin/env bash
# Open the current Helix buffer with mdd, using Ghostty when tmux cannot
# pass its graphics through. Helix runs :sh with non-tty stdin, so this
# implements the Fish wrapper's terminal selection without its stdin check.
set -euo pipefail

if (($# != 1)); then
	printf 'usage: %s <markdown-file>\n' "${0##*/}" >&2
	exit 2
fi

file=$1
case $file in
*.md|*.markdown) ;;
*)
	printf 'mdd-current: not a Markdown file: %s\n' "$file" >&2
	exit 1
	;;
esac

mdd_bin=$(command -v mdd) || {
	printf 'mdd-current: mdd is not installed\n' >&2
	exit 127
}

if [[ -n ${TMUX:-} && -n ${WAYLAND_DISPLAY:-}${DISPLAY:-} ]] && command -v ghostty >/dev/null 2>&1; then
	exec env -u TMUX -u TMUX_PANE ghostty --working-directory="$PWD" -e "$mdd_bin" "$file"
fi

exec "$mdd_bin" "$file"
