#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-remove-worktrees removes the selected worktree forcibly" {
	git worktree add -q -b feature "$WORK/feature worktree"
	printf 'untracked\n' >"$WORK/feature worktree/untracked.txt"
	export FZF_STUB_SELECT="$WORK/feature worktree"

	run "$REMOVE_WORKTREES"
	[ "$status" -eq 0 ]
	[ ! -e "$WORK/feature worktree" ]

	run cat "$FZF_STUB_ARGS"
	[[ "$output" == *'--multi'* ]]
	[[ "$output" == *'space:toggle'* ]]
}

@test "git-remove-worktrees does nothing when fzf is cancelled" {
	git worktree add -q -b feature "$WORK/feature"

	run "$REMOVE_WORKTREES"
	[ "$status" -eq 0 ]
	[ -d "$WORK/feature" ]
}
