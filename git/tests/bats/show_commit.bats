#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-show-commit offers the files of a commit" {
	printf 'more\n' >>alpha.txt
	git commit -q -am 'touch alpha'
	export FZF_STUB_SELECT='alpha.txt'

	run "$SHOW_COMMIT" --view cat HEAD
	[ "$status" -eq 0 ]
	[ "$output" = 'alpha.txt' ]

	run cat "$FZF_STUB_INPUT"
	[[ "$output" == *'alpha.txt'* ]]
}
