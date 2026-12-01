#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-push-force-origin'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-push-force-origin overwrites the remote branch'
		add_origin
		capture "$PUSH_ORIGIN"
		git commit -q --amend -m 'rewritten'
		expected=$(git rev-parse HEAD)

		capture "$PUSH_FORCE_ORIGIN"
		When call git --git-dir "$ORIGIN" rev-parse main
		The output should equal "$expected"
		The variable CAPTURE_STATUS should equal 0
	End
End
