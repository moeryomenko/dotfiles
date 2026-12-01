#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-fixup does nothing without a selection" {
	run "$FIXUP"
	[ "$status" -eq 0 ]
	[ ! -e "$STUB_BIN/history.calls" ]
}

@test "git-fixup folds staged changes into the selected commit" {
	git history -h >/dev/null 2>&1 || skip "git history subcommand not available"
	printf 'staged\n' >>alpha.txt
	git add alpha.txt
	export FZF_STUB_SELECT="$(git log -1 --format='%h %s')"

	run "$FIXUP"
	[ "$status" -eq 0 ]

	run git show HEAD:alpha.txt
	[[ "$output" == *'staged'* ]]

	run git status --porcelain
	[ -z "$output" ]
}
