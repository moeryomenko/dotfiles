#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-release-tag'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-release-tag creates a signed tag and pushes it'
		make_stub git 'case "$1" in describe) echo "v1.0.0" ;; shortlog) echo "feat: work" ;; *) printf "%s\n" "$*" >>"$STUB_BIN/git.calls" ;; esac'

		capture "$RELEASE_TAG" v1.1.0
		When call cat "$STUB_BIN/git.calls"
		The output should include 'tag --annotate'
		The output should include '--edit'
		The output should include 'v1.1.0'
		The output should include 'push --tags origin'
		The variable CAPTURE_STATUS should equal 0
	End
End
