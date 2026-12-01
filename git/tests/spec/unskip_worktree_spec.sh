#!/usr/bin/env bash

Include spec/spec_helper.sh

Describe 'git-unskip-worktree'
	BeforeEach 'setup_repo'
	AfterEach 'teardown_repo'

	It 'clears the bit only for the selected file'
		git update-index --skip-worktree -- alpha.txt beta.txt
		export FZF_STUB_SELECT='beta.txt'

		When call run_and_show_index "$UNSKIP_WORKTREE"
		The status should be success
		The output should equal "S alpha.txt
H beta.txt
H dir with space/gamma delta.txt"
	End

	It 'offers only entries marked skip-worktree'
		git update-index --skip-worktree -- alpha.txt beta.txt

		When call run_and_list_candidates "$UNSKIP_WORKTREE"
		The status should be success
		The output should equal "alpha.txt
beta.txt"
	End

	It 'offers nothing when no file is skipped'

		When call run_and_list_candidates "$UNSKIP_WORKTREE"
		The status should be success
		The output should be blank
	End

	It 'leaves the index untouched when the selection is empty'
		git update-index --skip-worktree -- alpha.txt

		When call run_and_show_index "$UNSKIP_WORKTREE"
		The status should be success
		The output should equal "S alpha.txt
H beta.txt
H dir with space/gamma delta.txt"
	End

	It 'runs fzf with bat preview and space toggle'

		When call run_and_assert_fzf_args "$UNSKIP_WORKTREE" \
			'-m' \
			'space:toggle' \
			'bat --paging=never --color=always'
		The status should be success
		The output should be blank
	End
End
