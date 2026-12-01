#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-detailed-reflog offers the reflog" {
	run "$DETAILED_REFLOG"
	[ "$status" -eq 0 ]

	run cat "$FZF_STUB_INPUT"
	[[ "$output" == *'initial commit'* ]]
}
