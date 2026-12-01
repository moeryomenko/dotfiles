#!/usr/bin/env bats

load test_helper

setup() {
	setup_repo
}

teardown() {
	teardown_repo
}

@test "clears the bit only for the selected file" {
	git update-index --skip-worktree -- alpha.txt beta.txt
	export FZF_STUB_SELECT='beta.txt'

	run "$UNSKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run git ls-files -v
	[ "$output" = $'S alpha.txt\nH beta.txt\nH dir with space/gamma delta.txt' ]
}

@test "offers only entries marked skip-worktree" {
	git update-index --skip-worktree -- alpha.txt beta.txt

	run "$UNSKIP_WORKTREE"
	[ "$status" -eq 0 ]

	candidates_as_lines
	run cat "$REPO/candidates.txt"
	[ "$output" = $'alpha.txt\nbeta.txt' ]
}

@test "does nothing when no file is skipped" {
	run "$UNSKIP_WORKTREE"
	[ "$status" -eq 0 ]

	candidates_as_lines
	[ ! -s "$REPO/candidates.txt" ]

	run git ls-files -v
	[ "$output" = $'H alpha.txt\nH beta.txt\nH dir with space/gamma delta.txt' ]
}

@test "runs fzf with bat preview and space toggle" {
	run "$UNSKIP_WORKTREE"
	[ "$status" -eq 0 ]

	run grep -qxF -e '-m' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qF -e 'space:toggle' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]

	run grep -qF -e 'bat --paging=never --color=always' "$FZF_STUB_ARGS"
	[ "$status" -eq 0 ]
}
