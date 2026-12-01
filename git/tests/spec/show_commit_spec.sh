#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-show-commit'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-show-commit prints usage without a commit'
		capture "$SHOW_COMMIT"
		When call cat "$WORK/err"
		The output should include 'Usage:'
		The variable CAPTURE_STATUS should equal 1
	End

	It 'git-show-commit rejects a missing viewer'
		capture "$SHOW_COMMIT" --view no-such-viewer HEAD
		When call cat "$WORK/err"
		The output should include "viewer command 'no-such-viewer' not found"
		The variable CAPTURE_STATUS should equal 1
	End
End
