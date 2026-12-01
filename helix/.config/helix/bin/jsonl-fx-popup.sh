#!/usr/bin/env bash
# Open one line of a JSONL file in fx inside a tmux popup.
#
# Usage: jsonl-fx-popup.sh <file.jsonl> <line-number>
#
# Only .jsonl files are accepted. Intended to be called from Helix:
#   :sh ~/.config/helix/bin/jsonl-fx-popup.sh '%{buffer_name}' %{cursor_line}
set -euo pipefail

if (($# != 2)); then
	printf 'usage: %s <file.jsonl> <line>\n' "${0##*/}" >&2
	exit 2
fi

file=$1
line=$2

case $file in
*.jsonl) ;;
*)
	printf 'jsonl-fx: not a .jsonl file: %s\n' "$file" >&2
	exit 1
	;;
esac

if [[ ! -r $file ]]; then
	printf 'jsonl-fx: cannot read %s\n' "$file" >&2
	exit 1
fi

if [[ ! $line =~ ^[1-9][0-9]*$ ]]; then
	printf 'jsonl-fx: invalid line number: %s\n' "$line" >&2
	exit 2
fi

json=$(sed -n "${line}p" -- "$file")

if [[ -z $json ]]; then
	printf 'jsonl-fx: %s has no line %s\n' "$file" "$line" >&2
	exit 1
fi

if [[ -z ${TMUX:-} ]]; then
	printf 'jsonl-fx: not running inside tmux\n' >&2
	exit 1
fi

fx_bin=$(command -v fx) || {
	printf 'jsonl-fx: fx is not installed\n' >&2
	exit 1
}

file=$(realpath -- "$file")

# Quote a path for the POSIX shell that runs the popup command.
shquote() {
	printf "'%s'" "${1//\'/\'\\\'\'}"
}

popup_cmd="sed -n '${line}p' -- $(shquote "$file") | $(shquote "$fx_bin")"
title="fx: ${file##*/}:${line}"

tmux display-popup -E -w 90% -h 90% -d "$(dirname -- "$file")" -T "$title" \
	"$popup_cmd"
