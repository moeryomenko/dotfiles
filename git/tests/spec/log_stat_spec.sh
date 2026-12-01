#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-log-stat'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-log-stat renders the commit history with stats'
		capture "$LOG_STAT"
		When call cat "$WORK/out"
		The output should include 'initial commit'
		The variable CAPTURE_STATUS should equal 0
	End
End
