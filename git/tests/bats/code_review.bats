#!/usr/bin/env bats

load test_helper

setup() {
	init_repo
}

teardown() {
	teardown_work
}

@test "git-code-review prints usage" {
	run "$CODE_REVIEW" --help
	[ "$status" -eq 1 ]
	[[ "$output" == *'Usage: git code-review'* ]]
}

@test "git-code-review reports an empty review range" {
	run "$CODE_REVIEW" main main
	[ "$status" -eq 0 ]
	[[ "$output" == *"No commits to review"* ]]
}

@test "git-code-review checks out a commit, runs the command and returns" {
	git checkout -q -b target
	git checkout -q main
	printf 'second\n' >second.txt
	git add second.txt
	git commit -q -m 'second commit'
	export FZF_STUB_SELECT="$(git log -1 --format='%h %s' main)"

	run "$CODE_REVIEW" main target --command 'echo RAN'
	[ "$status" -eq 0 ]
	[[ "$output" == *'Running command: echo RAN'* ]]
	[[ "$output" == *'RAN'* ]]
	[[ "$output" == *'Exiting code review.'* ]]

	run git rev-parse --abbrev-ref HEAD
	[ "$output" = 'main' ]
}
