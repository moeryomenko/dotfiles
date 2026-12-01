#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-regression-testing stops without a selected commit" {
	make_stub nvim 'true'

	run "$REGRESSION_TESTING" 'true'
	[ "$status" -eq 0 ]
	[ ! -e .git/BISECT_START ]
}
