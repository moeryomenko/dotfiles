#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-rename-current-branch renames local and remote branches" {
	add_origin
	git push -q -u origin main

	run "$RENAME_CURRENT_BRANCH" renamed
	[ "$status" -eq 0 ]

	run git branch --show-current
	[ "$output" = 'renamed' ]

	run git --git-dir "$ORIGIN" rev-parse --verify renamed
	[ "$status" -eq 0 ]

	run git --git-dir "$ORIGIN" show-ref --verify refs/heads/main
	[ "$status" -ne 0 ]

	run git rev-parse --abbrev-ref '@{u}'
	[ "$output" = 'origin/renamed' ]
}
