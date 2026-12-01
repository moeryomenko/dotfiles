#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-ignore'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-ignore appends the pattern to .gitignore'
		capture "$IGNORE" 'build/'
		When call cat .gitignore
		The output should equal 'build/'
		The variable CAPTURE_STATUS should equal 0
	End

	It 'git-ignore writes into GIT_PREFIX when invoked from a subdirectory'
		mkdir -p sub
		export GIT_PREFIX='sub/'

		capture "$IGNORE" '*.log'
		When call cat sub/.gitignore
		The output should equal '*.log'
		The variable CAPTURE_STATUS should equal 0
	End
End
