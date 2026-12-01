#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-hfixup apply folds fixup stashes into their commits" {
	git history -h >/dev/null 2>&1 || skip "git history subcommand not available"
	sha=$(git rev-parse HEAD)
	printf 'change\n' >>alpha.txt
	git stash push -q -m "fixup! $sha subject"

	run fish "$HFIXUP" apply
	[ "$status" -eq 0 ]

	run git stash list
	[ -z "$output" ]

	run git show HEAD:alpha.txt
	[[ "$output" == *'change'* ]]

	run git status --porcelain
	[ -z "$output" ]
}
