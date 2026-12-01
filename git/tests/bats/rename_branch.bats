#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-rename-branch renames any local and remote branch" {
	add_origin
	git push -q -u origin main
	git checkout -q -b old
	git push -q -u origin old
	git checkout -q main

	run "$RENAME_BRANCH" old new
	[ "$status" -eq 0 ]

	run git branch --list new
	[[ "$output" == *'new'* ]]

	run git --git-dir "$ORIGIN" rev-parse --verify new
	[ "$status" -eq 0 ]

	run git --git-dir "$ORIGIN" show-ref --verify refs/heads/old
	[ "$status" -ne 0 ]
}
