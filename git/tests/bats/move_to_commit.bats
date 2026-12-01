#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-move-to-commit offers the commit history" {
	run "$MOVE_TO_COMMIT"
	[ "$status" -eq 0 ]

	run cat "$FZF_STUB_INPUT"
	[[ "$output" == *'initial commit'* ]]
}
