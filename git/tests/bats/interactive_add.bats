#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-interactive-add stages the selected file" {
	printf 'new\n' >new.txt
	export FZF_STUB_SELECT='new.txt'

	run "$INTERACTIVE_ADD"
	[ "$status" -eq 0 ]

	run git status --porcelain -- new.txt
	[ "$output" = 'A  new.txt' ]
}
