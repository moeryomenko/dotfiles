#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-remove-merged-branches deletes only merged branches" {
	add_origin
	git push -q -u origin main

	git checkout -q -b merged
	git push -q -u origin merged
	git checkout -q main

	git checkout -q -b unmerged
	printf 'unmerged\n' >>beta.txt
	git commit -q -am 'unmerged work'
	git push -q -u origin unmerged
	git checkout -q main

	run "$REMOVE_MERGED_BRANCHES" main
	[ "$status" -eq 0 ]

	run git branch --list merged
	[ -z "$output" ]

	run git branch --list unmerged
	[[ "$output" == *'unmerged'* ]]
}
