#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-release-patch-tag'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-release-patch-tag bumps the patch version'
		make_stub git 'if [ "$1" = tag ]; then printf "v1.2.3\nv1.2.2\n"; else printf "%s\n" "$*" >>"$STUB_BIN/git.calls"; fi'

		capture "$RELEASE_PATCH_TAG"
		When call cat "$STUB_BIN/git.calls"
		The output should equal 'release-tag v1.2.4'
		The variable CAPTURE_STATUS should equal 0
	End
End
