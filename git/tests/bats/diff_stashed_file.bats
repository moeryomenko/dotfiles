#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-diff-stashed-file prints the selected file name" {
	printf 'changed\n' >>alpha.txt
	git stash push -q -m 'stash'
	export FZF_STUB_SELECT='alpha.txt'

	run "$DIFF_STASHED_FILE" 0
	[ "$status" -eq 0 ]
	[ "$output" = 'alpha.txt' ]
}
