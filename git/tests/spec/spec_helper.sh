#!/usr/bin/env bash
# shellcheck disable=SC2034
# Shared setup for the custom git command specs.

SUPPORT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../support" && pwd -P)
COMMANDS_DIR=$(cd -- "$SUPPORT_DIR/../.." && pwd -P)
GIT_COMMANDS="$COMMANDS_DIR/.config/git-commands"

ALL_BRANCHES="$GIT_COMMANDS/git-all-branches"
ARCHIVE_UNTRACKED="$GIT_COMMANDS/git-archive-untracked"
CODE_REVIEW="$GIT_COMMANDS/git-code-review"
COMMIT_MODEFIED="$GIT_COMMANDS/git-commit-modefied"
DETAILED_LOG="$GIT_COMMANDS/git-detailed-log"
DETAILED_REFLOG="$GIT_COMMANDS/git-detailed-reflog"
DIFF_STASHED_FILE="$GIT_COMMANDS/git-diff-stashed-file"
FIXUP="$GIT_COMMANDS/git-fixup"
HFIXUP="$GIT_COMMANDS/git-hfixup"
IGNORE="$GIT_COMMANDS/git-ignore"
INTERACTIVE_ADD="$GIT_COMMANDS/git-interactive-add"
LIST_STASH_DIFF="$GIT_COMMANDS/git-list-stash-diff"
LOG_GRAPH="$GIT_COMMANDS/git-log-graph"
LOG_STAT="$GIT_COMMANDS/git-log-stat"
MOVE_TO_COMMIT="$GIT_COMMANDS/git-move-to-commit"
POP_SELECTED_STASH="$GIT_COMMANDS/git-pop-selected-stash"
PUSH_FORCE_ORIGIN="$GIT_COMMANDS/git-push-force-origin"
PUSH_ORIGIN="$GIT_COMMANDS/git-push-origin"
REF_CHECKOUT="$GIT_COMMANDS/git-ref-checkout"
REGRESSION_TESTING="$GIT_COMMANDS/git-regression-testing"
RELEASE_MINOR_TAG="$GIT_COMMANDS/git-release-minor-tag"
RELEASE_PATCH_TAG="$GIT_COMMANDS/git-release-patch-tag"
RELEASE_TAG="$GIT_COMMANDS/git-release-tag"
REMOVE_MERGED_BRANCHES="$GIT_COMMANDS/git-remove-merged-branches"
REMOVE_SELECTED_STASH="$GIT_COMMANDS/git-remove-selected-stash"
RENAME_BRANCH="$GIT_COMMANDS/git-rename-branch"
RENAME_CURRENT_BRANCH="$GIT_COMMANDS/git-rename-current-branch"
SEARCH="$GIT_COMMANDS/git-search"
SHOW_COMMIT="$GIT_COMMANDS/git-show-commit"
SKIP_WORKTREE="$GIT_COMMANDS/git-skip-worktree"
SMTP_SEND_EMAIL="$GIT_COMMANDS/git-smtp-send-email"
STASH_CHANGED_FILES="$GIT_COMMANDS/git-stash-changed-files"
STASH_FIXUP="$GIT_COMMANDS/git-stash-fixup"
SYNC_SUBMODULES="$GIT_COMMANDS/git-sync-submodules"
UNSKIP_WORKTREE="$GIT_COMMANDS/git-unskip-worktree"

setup_repo() {
	export GIT_CONFIG_GLOBAL=/dev/null
	export GIT_CONFIG_NOSYSTEM=1
	export PATH="$SUPPORT_DIR/bin:$PATH"
	export FZF_STUB_ARGS FZF_STUB_INPUT FZF_STUB_SELECT=''

	REPO=$(mktemp -d "${SHELLSPEC_TMPBASE}/repo.XXXXXX")
	export FZF_STUB_ARGS="$REPO/fzf.args"
	export FZF_STUB_INPUT="$REPO/fzf.input"

	cd -- "$REPO" || return 1
	git init -q
	git config user.email tests@example.com
	git config user.name 'Test Suite'
	mkdir -p 'dir with space'
	printf 'alpha\n' >alpha.txt
	printf 'beta\n' >beta.txt
	printf 'gamma\n' >'dir with space/gamma delta.txt'
	printf 'untracked\n' >untracked.txt
	git add alpha.txt beta.txt 'dir with space/gamma delta.txt'
	git commit -q -m init
}

teardown_repo() {
	cd -- / || return 0
	[[ -n ${REPO:-} && -d $REPO ]] && rm -rf -- "$REPO"
}

init_repo() {
	export GIT_CONFIG_GLOBAL=/dev/null
	export GIT_CONFIG_NOSYSTEM=1

	WORK=$(mktemp -d "${SHELLSPEC_TMPBASE}/work.XXXXXX")
	REPO="$WORK/repo"
	ORIGIN="$WORK/origin.git"
	STUB_BIN="$WORK/stubs"
	mkdir -p "$REPO" "$STUB_BIN" "$WORK/home"

	export WORK REPO ORIGIN STUB_BIN
	export HOME="$WORK/home"
	export PATH="$STUB_BIN:$SUPPORT_DIR/bin:$GIT_COMMANDS:$PATH"
	export FZF_STUB_ARGS="$WORK/fzf.args"
	export FZF_STUB_INPUT="$WORK/fzf.input"
	export FZF_STUB_SELECT=''

	cd -- "$REPO" || return 1
	git init -q -b main
	git config user.email tests@example.com
	git config user.name 'Test Suite'
	printf 'alpha\n' >alpha.txt
	printf 'beta\n' >beta.txt
	git add alpha.txt beta.txt
	git commit -q -m 'initial commit'
}

teardown_work() {
	cd -- / || return 0
	[[ -n ${WORK:-} && -d $WORK ]] && rm -rf -- "$WORK"
}

add_origin() {
	git init -q --bare "$ORIGIN"
	git remote add origin "$ORIGIN"
}

capture() {
	CAPTURE_STATUS=0
	"$@" >"$WORK/out" 2>"$WORK/err" || CAPTURE_STATUS=$?
}

make_stub() {
	local name=$1
	shift
	{
		printf '%s\n' '#!/usr/bin/env bash'
		printf '%s\n' "$@"
	} >"$STUB_BIN/$name"
	chmod +x "$STUB_BIN/$name"
}

run_and_show_index() {
	"$1" || return 1
	git ls-files -v
}

run_and_list_candidates() {
	"$1" || return 1
	tr '\0' '\n' <"$FZF_STUB_INPUT"
}

run_and_assert_fzf_args() {
	local script=$1
	shift

	"$script" || return 1

	local pattern
	for pattern in "$@"; do
		if ! grep -qF -e "$pattern" "$FZF_STUB_ARGS"; then
			printf 'missing fzf argument: %s\n' "$pattern"
			return 1
		fi
	done
}
