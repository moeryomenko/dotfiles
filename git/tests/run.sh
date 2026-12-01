#!/usr/bin/env bash
# Run the shellspec and bats suites for the custom git commands.
#
# Usage: run.sh [COMMAND...]
#
# Without arguments every suite runs. Otherwise only the suites of the
# given commands run. COMMAND may be written as git-log-graph, log-graph,
# or log_graph.

set -Eeuo pipefail

tests_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

usage() {
	cat <<EOF
Usage: ${0##*/} [COMMAND...]

Run the shellspec and bats suites, or only the suites of the given
commands. COMMAND may be written as git-log-graph, log-graph, or
log_graph.
EOF
}

spec_files=()
bats_files=()

if (($# == 0)); then
	spec_files=("spec")
	bats_files=("$tests_dir/bats")
else
	for command in "$@"; do
		case $command in
		-h | --help)
			usage
			exit 0
			;;
		esac

		name=${command#git-}
		name=${name//-/_}

		spec_file="$tests_dir/spec/${name}_spec.sh"
		bats_file="$tests_dir/bats/${name}.bats"

		if [[ ! -f $spec_file && ! -f $bats_file ]]; then
			printf 'error: no suite found for command: %s\n' "$command" >&2
			usage >&2
			exit 2
		fi

		[[ -f $spec_file ]] && spec_files+=("spec/${name}_spec.sh")
		[[ -f $bats_file ]] && bats_files+=("$bats_file")
	done
fi

status=0

if ((${#spec_files[@]})); then
	if command -v shellspec >/dev/null 2>&1; then
		printf '== shellspec ==\n'
		(cd -- "$tests_dir" && shellspec "${spec_files[@]}") || status=1
	else
		printf 'skip: shellspec is not installed\n' >&2
		status=1
	fi
fi

if ((${#bats_files[@]})); then
	if command -v bats >/dev/null 2>&1; then
		printf '== bats ==\n'
		bats "${bats_files[@]}" || status=1
	else
		printf 'skip: bats is not installed\n' >&2
		status=1
	fi
fi

exit "$status"
