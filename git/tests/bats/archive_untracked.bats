#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-archive-untracked archives untracked files" {
	printf 'untracked\n' >untracked.txt

	run "$ARCHIVE_UNTRACKED"
	[ "$status" -eq 0 ]
	[ -f "$HOME/repo-backup-untracked.tar.xz" ]

	run tar tf "$HOME/repo-backup-untracked.tar.xz"
	[[ "$output" == *'untracked.txt'* ]]
}
