#!/usr/bin/env bash

Include spec/spec_helper.sh

Describe 'git-skip-worktree'
	BeforeEach 'setup_repo'
	AfterEach 'teardown_repo'

	It 'marks only the selected file'
		export FZF_STUB_SELECT='alpha.txt'

		When call run_and_show_index "$SKIP_WORKTREE"
		The status should be success
		The output should equal "S alpha.txt
H beta.txt
H dir with space/gamma delta.txt"
	End

	It 'keeps filenames with spaces intact'
		export FZF_STUB_SELECT='dir with space/gamma delta.txt'

		When call run_and_show_index "$SKIP_WORKTREE"
		The status should be success
		The output should equal "H alpha.txt
H beta.txt
S dir with space/gamma delta.txt"
	End

	It 'changes nothing when the selection is empty'

		When call run_and_show_index "$SKIP_WORKTREE"
		The status should be success
		The output should equal "H alpha.txt
H beta.txt
H dir with space/gamma delta.txt"
	End

	It 'offers only tracked files'

		When call run_and_list_candidates "$SKIP_WORKTREE"
		The status should be success
		The output should equal "alpha.txt
beta.txt
dir with space/gamma delta.txt"
	End

	It 'runs fzf in multi-select mode with bat preview and space toggle'

		When call run_and_assert_fzf_args "$SKIP_WORKTREE" \
			'-m' \
			'--read0' \
			'--print0' \
			'space:toggle' \
			'bat --paging=never --color=always'
		The status should be success
		The output should be blank
	End

	It 'resolves paths relative to GIT_PREFIX'
		export GIT_PREFIX='dir with space/'
		export FZF_STUB_SELECT='gamma delta.txt'

		When call run_and_show_index "$SKIP_WORKTREE"
		The status should be success
		The output should equal "H alpha.txt
H beta.txt
S dir with space/gamma delta.txt"
	End
End
