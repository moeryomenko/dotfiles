#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-log-graph'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-log-graph renders the commit history'
		capture "$LOG_GRAPH"
		When call cat "$WORK/out"
		The output should include 'initial commit'
		The variable CAPTURE_STATUS should equal 0
	End
End
