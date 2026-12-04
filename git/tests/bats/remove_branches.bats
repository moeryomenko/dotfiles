#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-remove-branches removes the selected merged branch" {
	git branch feature
	export FZF_STUB_SELECT=feature

	run "$REMOVE_BRANCHES"
	[ "$status" -eq 0 ]

	run git branch --list feature
	[ -z "$output" ]

	run cat "$FZF_STUB_ARGS"
	[[ "$output" == *'--multi'* ]]
	[[ "$output" == *'space:toggle'* ]]
}

@test "git-remove-branches does nothing when fzf is cancelled" {
	git branch feature

	run "$REMOVE_BRANCHES"
	[ "$status" -eq 0 ]

	run git branch --list feature
	[ -n "$output" ]
}

@test "git-remove-branches leaves unmerged selected branches intact" {
	git switch -q -c feature
	printf 'feature\n' >feature.txt
	git add feature.txt
	git commit -q -m feature
	git switch -q main
	export FZF_STUB_SELECT=feature

	run "$REMOVE_BRANCHES"
	[ "$status" -ne 0 ]

	run git branch --list feature
	[ -n "$output" ]
}
