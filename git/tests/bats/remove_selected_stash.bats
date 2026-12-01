#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-remove-selected-stash drops only the selected stash" {
	printf 'first\n' >>alpha.txt
	git stash push -q -m 'stash-one'
	printf 'second\n' >>beta.txt
	git stash push -q -m 'stash-two'
	export FZF_STUB_SELECT="$(git stash list | head -1)"

	run "$REMOVE_SELECTED_STASH"
	[ "$status" -eq 0 ]

	run git stash list
	[[ "$output" == *'stash-one'* ]]
	[[ "$output" != *'stash-two'* ]]
}
