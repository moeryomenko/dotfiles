#!/usr/bin/env bash
# shellcheck disable=SC2016

Include spec/spec_helper.sh

Describe 'git-smtp-send-email'
	BeforeEach 'init_repo'
	AfterEach 'teardown_work'

	It 'git-smtp-send-email reads the password and forwards its arguments'
		make_stub pass 'printf "%s\n" "$*" >>"$STUB_BIN/pass.calls"; echo secret'
		make_stub git 'printf "%s\n" "$*" >>"$STUB_BIN/git.calls"'

		capture "$SMTP_SEND_EMAIL" --dry-run patch.mbox
		When call cat "$STUB_BIN/git.calls"
		The output should equal 'send-email --smtp-pass=secret --dry-run patch.mbox'
		The variable CAPTURE_STATUS should equal 0
		The contents of file "$STUB_BIN/pass.calls" should equal 'show moeryomenko/emails/gmail'
	End
End
