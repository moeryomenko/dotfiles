#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-stash-changed-files stashes the selected file" {
	printf 'changed\n' >>alpha.txt
	export FZF_STUB_SELECT='./alpha.txt'

	run "$STASH_CHANGED_FILES" wip
	[ "$status" -eq 0 ]

	run git stash list
	[[ "$output" == *'wip'* ]]

	run git status --porcelain
	[ -z "$output" ]
}
