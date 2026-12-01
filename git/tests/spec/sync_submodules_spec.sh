#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-sync-submodules'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-sync-submodules restores the recorded submodule commit'
		mkdir -p fixtures
		git init -q -b main fixtures/sub
		git -C fixtures/sub config user.email tests@example.com
		git -C fixtures/sub config user.name 'Test Suite'
		printf 'one\n' >fixtures/sub/file.txt
		git -C fixtures/sub add file.txt
		git -C fixtures/sub commit -q -m 'sub one'
		recorded=$(git -C fixtures/sub rev-parse HEAD)
		git -c protocol.file.allow=always submodule add -q ./fixtures/sub sub
		git commit -q -m 'add submodule'
		printf 'two\n' >fixtures/sub/file.txt
		git -C fixtures/sub commit -q -am 'sub two'

		capture fish "$SYNC_SUBMODULES"
		When call git -C sub rev-parse HEAD
		The output should equal "$recorded"
		The variable CAPTURE_STATUS should equal 0
	End
End
