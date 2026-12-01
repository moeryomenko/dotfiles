#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-commit-modefied'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-commit-modefied commits modified files with a sign-off'
		make_stub editor 'printf "test commit\n" >"$1.new"; cat "$1" >>"$1.new"; mv "$1.new" "$1"'
		export GIT_EDITOR="$STUB_BIN/editor"
		printf 'changed\n' >>alpha.txt

		capture "$COMMIT_MODEFIED"
		When call git log -1 --format=%B
		The output should include 'test commit'
		The output should include 'Signed-off-by:'
		The variable CAPTURE_STATUS should equal 0
	End
End
