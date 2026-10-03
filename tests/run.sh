#!/usr/bin/env bash
set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PROMPT_BUNDLE_ROOT="$ROOT"
export PROMPT_BUNDLE_ROOT
# shellcheck source=../prompt.sh
. "$ROOT/prompt.sh"

fail=0
assert_eq() {
    expected="$1"
    actual="$2"
    label="$3"
    if [ "$expected" = "$actual" ]; then
        printf 'ok: %s\n' "$label"
    else
        printf 'not ok: %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
        fail=1
    fi
}

assert_eq "true" "$(prompt_bundle_config_get show_exit_zero false)" "reads boolean config"
assert_eq "fallback" "$(prompt_bundle_config_get missing_key fallback)" "falls back for missing key"
assert_eq "[0]" "$(prompt_bundle_exit_segment 0)" "formats zero status"
assert_eq "[7]" "$(prompt_bundle_exit_segment 7)" "formats failed status"

override="$(mktemp)"
printf '[prompt]\nexit_prefix = "<"\nexit_suffix = ">"\n' > "$override"
assert_eq "<3>" "$(PROMPT_BUNDLE_CONFIG="$override" prompt_bundle_exit_segment 3)" "honours config override"
rm -f "$override"

prompt_bundle_install
case "${PROMPT_COMMAND:-}" in
    *prompt_bundle_update*) printf 'ok: installs prompt hook\n' ;;
    *) printf 'not ok: installs prompt hook\n' >&2; fail=1 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if command -v git >/dev/null 2>&1; then
    (
        cd "$tmp" || exit 1
        git init -q
        git checkout -q -b main
    )
    branch="$(
        cd "$tmp" || exit 1
        PROMPT_BUNDLE_ROOT="$ROOT" bash -c '. "$PROMPT_BUNDLE_ROOT/prompt.sh"; prompt_bundle_git_branch'
    )"
    assert_eq "main" "$branch" "reads git branch"
else
    printf 'ok: git not installed, branch test skipped\n'
fi

if [ "$fail" -ne 0 ]; then
    exit 1
fi
printf 'all tests passed\n'
