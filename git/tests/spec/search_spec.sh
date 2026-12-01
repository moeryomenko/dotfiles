#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-search'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-search finds text in any commit'
		git checkout -q -b side
		printf 'MAGIC_TOKEN\n' >magic.txt
		git add magic.txt
		git commit -q -m 'add magic'
		git checkout -q main

		capture "$SEARCH" MAGIC_TOKEN
		When call cat "$WORK/out"
		The output should include 'MAGIC_TOKEN'
		The variable CAPTURE_STATUS should equal 0
	End
End
