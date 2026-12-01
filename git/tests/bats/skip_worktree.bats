#!/usr/bin/env bats

load test_helper

setup() {
	setup_repo
}

teardown() {
	teardown_repo
}

@test "marks only the selected file" {
	export FZF_STUB_SELECT='alpha.txt'

	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run git ls-files -v
	[ "$output" = $'S alpha.txt\nH beta.txt\nH dir with space/gamma delta.txt' ]
}

@test "keeps filenames with spaces intact" {
	export FZF_STUB_SELECT='dir with space/gamma delta.txt'

	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run git ls-files -v
	[ "$output" = $'H alpha.txt\nH beta.txt\nS dir with space/gamma delta.txt' ]
}

@test "changes nothing when the selection is empty" {
	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run git ls-files -v
	[ "$output" = $'H alpha.txt\nH beta.txt\nH dir with space/gamma delta.txt' ]
}

@test "offers only tracked files" {
	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	candidates_as_lines

	run cat "$REPO/candidates.txt"
	[ "$output" = $'alpha.txt\nbeta.txt\ndir with space/gamma delta.txt' ]
}

@test "runs fzf in multi-select mode with bat preview and space toggle" {
	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run grep -qxF -e '-m' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qxF -e '--read0' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qxF -e '--print0' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qF -e 'space:toggle' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qF -e 'bat --paging=never --color=always' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]
}

@test "resolves paths relative to GIT_PREFIX" {
	export GIT_PREFIX='dir with space/'
	export FZF_STUB_SELECT='gamma delta.txt'

	run "$SKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run git ls-files -v
	[ "$output" = $'H alpha.txt\nH beta.txt\nS dir with space/gamma delta.txt' ]
}
