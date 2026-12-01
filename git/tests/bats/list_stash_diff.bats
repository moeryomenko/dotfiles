#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-list-stash-diff prints the selected stash" {
	printf 'changed\n' >>alpha.txt
	git stash push -q -m 'stash-one'
	export FZF_STUB_SELECT="$(git stash list | head -1)"

	run "$LIST_STASH_DIFF"
	[ "$status" -eq 0 ]
	[[ "$output" == *'stash@{0}'* ]]
	[[ "$output" == *'stash-one'* ]]
}
