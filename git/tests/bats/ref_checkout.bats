#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-ref-checkout offers the reflog" {
	run "$REF_CHECKOUT"
	[ "$status" -eq 0 ]

	run cat "$FZF_STUB_INPUT"
	[[ "$output" == *'initial commit'* ]]
}
