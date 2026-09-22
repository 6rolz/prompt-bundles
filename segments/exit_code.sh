# shellcheck shell=bash
# Exit status segment for the prompt renderer.
prompt_bundle_exit_segment() {
    status="${1:-0}"
    prefix="$(prompt_bundle_config_get exit_prefix "[")"
    suffix="$(prompt_bundle_config_get exit_suffix "]")"
    printf '%s%s%s' "$prefix" "$status" "$suffix"
}
