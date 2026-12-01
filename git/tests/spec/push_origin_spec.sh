#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-push-origin'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-push-origin pushes the branch and sets its upstream'
		add_origin

		capture "$PUSH_ORIGIN"
		When call git rev-parse --abbrev-ref --symbolic-full-name '@{u}'
		The output should equal 'origin/main'
		The variable CAPTURE_STATUS should equal 0
	End
End
