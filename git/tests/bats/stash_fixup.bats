#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-stash-fixup turns a stash into a fixup commit" {
	sha=$(git rev-parse --short HEAD)
	printf 'fix\n' >>alpha.txt
	git stash push -q -m "fixup $sha"

	run "$STASH_FIXUP"
	[ "$status" -eq 0 ]

	run git log -1 --format=%s
	[ "$output" = "fixup! initial commit" ]

	run git status --porcelain
	[ -z "$output" ]
}
