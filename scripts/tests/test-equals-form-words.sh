#!/bin/bash
#
# Value options written as one word (`claude --model=opus <TAB>`).
#
# The option specs describe `--opt value`. So `_claude` rewrites every
# `--opt=value` word before the cursor as two words before it calls
# `_arguments`. Without that, the word is taken as a positional, and what
# should come after it (the command list, a subcommand's own argument) is no
# longer offered. An alias such as
# `alias claude="command claude --add-dir=DIR"` puts such a word on every
# command line. This test covers:
#   - the command list after `--opt=value`, typed or added by an alias
#   - a value that is also a command name (`--name=update`) is not the command
#   - a command after `--opt=value` is still found
#   - a subcommand's own positional after `--opt=value`

set -e
TEST_NAME=test-equals-form-words
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_common_deps

home=$(make_test_home)
alias_home=$(make_test_home)
trap 'rm -rf "$home" "$alias_home"' EXIT

work="$home/work"
mkdir -p "$work/alpha-dir"
printf '%s\n' "alias claude='command claude --add-dir=$work'" >> "$alias_home/.zshrc"

log "case 1: 'claude --model=opus <TAB>' lists the commands"
output=$(run_completion "$home" "$work" 'claude --model=opus \t')
assert_no_completion_errors "$output"
assert_contains "self-hosted-runner" "$output" "command list after --model=opus"

log "case 2: an alias that adds '--add-dir=<dir>' still lists the commands"
output=$(run_completion "$alias_home" "$work" 'claude \t')
assert_no_completion_errors "$output"
assert_contains "self-hosted-runner" "$output" "command list behind an alias with --add-dir=<dir>"

log "case 3: 'claude --name=update <TAB>' lists the commands ('update' is the name)"
output=$(run_completion "$home" "$work" 'claude --name=update \t')
assert_no_completion_errors "$output"
assert_contains "self-hosted-runner" "$output" "command list after --name=update"

log "case 4: 'claude --add-dir=<dir> mcp <TAB>' lists the mcp commands"
output=$(run_completion "$home" "$work" "claude --add-dir=$work mcp \\t")
assert_no_completion_errors "$output"
assert_contains "add-json" "$output" "mcp commands after --add-dir=<dir>"

log "case 5: 'claude plugin marketplace add --scope=user <TAB>' offers the source"
output=$(run_completion "$home" "$work" 'claude plugin marketplace add --scope=user \t')
assert_no_completion_errors "$output"
assert_contains "alpha-dir" "$output" "marketplace source after --scope=user"

pass "equals-form words OK"
