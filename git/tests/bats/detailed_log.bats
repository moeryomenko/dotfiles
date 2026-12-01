#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-detailed-log offers the commit history" {
	run "$DETAILED_LOG"
	[ "$status" -eq 0 ]

	run cat "$FZF_STUB_INPUT"
	[[ "$output" == *'initial commit'* ]]
}
