#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-pop-selected-stash pops the selected stash" {
	printf 'changed\n' >>alpha.txt
	git stash push -q -m 'stash-one'
	export FZF_STUB_SELECT="$(git stash list | head -1)"

	run "$POP_SELECTED_STASH"
	[ "$status" -eq 0 ]

	run git stash list
	[ -z "$output" ]

	run cat alpha.txt
	[[ "$output" == *'changed'* ]]
}
