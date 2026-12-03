#!/bin/bash
#
# Test for value options written with `=` (`claude --model=opus <TAB>`).
#
# A value option typed as `--opt=value` is one word. The option specs must
# accept that form, or `_arguments` leaves the word unconsumed and the
# command list after it disappears. This happened with an alias such as
# `alias claude="command claude --add-dir=DIR"`, which puts the flag before
# the cursor. This test covers:
#   - `--opt=value` and `--opt value` both leave the command list in place
#   - the same for a top-level flag with `=` and for a subcommand flag
#   - none of the above prints a zsh error

set -e
TEST_NAME=test-equals-value-options
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_common_deps

home=$(make_test_home)
trap 'rm -rf "$home"' EXIT

work="$home/work"
mkdir -p "$work/alpha-dir"

assert_clean() {
    local output="$1"
    assert_no_completion_errors "$output"
}

complete() { run_completion "$home" "$work" "$1"; }

log "case 1: 'claude --model=opus <TAB>' still lists the commands"
output=$(complete 'claude --model=opus \t')
assert_clean "$output"
assert_contains "agents" "$output" "command list after --model="

log "case 2: 'claude --add-dir=<dir> <TAB>' still lists the commands"
output=$(complete "claude --add-dir=$work \\t")
assert_clean "$output"
assert_contains "agents" "$output" "command list after --add-dir="

log "case 3: 'claude --add-dir <dir> <TAB>' still lists the commands"
output=$(complete "claude --add-dir $work \\t")
assert_clean "$output"
assert_contains "agents" "$output" "command list after --add-dir <dir>"

log "case 4: 'claude agents --model=opus --<TAB>' still lists agents flags"
output=$(complete 'claude agents --model=opus --\t')
assert_clean "$output"
assert_contains "--all" "$output" "agents flags after --model="

pass "equals-form value options OK"
