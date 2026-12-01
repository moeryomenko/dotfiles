#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-hfixup'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-hfixup prints its help'
		capture fish "$HFIXUP" --help
		When call cat "$WORK/out"
		The output should include 'git hfixup apply'
		The variable CAPTURE_STATUS should equal 0
	End

	It 'git-hfixup rejects unknown subcommands'
		capture fish "$HFIXUP" bogus
		When call cat "$WORK/err"
		The output should include 'Unknown subcommand: bogus'
		The variable CAPTURE_STATUS should equal 1
	End

	It 'git-hfixup apply reports when there is nothing to apply'
		capture fish "$HFIXUP" apply
		When call cat "$WORK/out"
		The output should include 'No fixup stashes found.'
		The variable CAPTURE_STATUS should equal 0
	End
End
