#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-all-branches'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-all-branches lists every branch'
		git checkout -q -b feature-x

		capture "$ALL_BRANCHES"
		When call cat "$WORK/out"
		The output should include 'feature-x'
		The output should include 'main'
		The variable CAPTURE_STATUS should equal 0
	End
End
