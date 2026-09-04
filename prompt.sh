# shellcheck shell=bash
# Shared prompt renderer. Sourced by .bashrc and safe to load from tests.

if [ -n "${BASH_SOURCE:-}" ]; then
    _prompt_src="${BASH_SOURCE[0]}"
else
    _prompt_src="$0"
fi
PROMPT_BUNDLE_ROOT="${PROMPT_BUNDLE_ROOT:-$(CDPATH= cd -- "$(dirname -- "$_prompt_src")" && pwd)}"
export PROMPT_BUNDLE_ROOT
unset _prompt_src

prompt_bundle_config_get() {
    key="$1"
    default="$2"
    config_file="${PROMPT_BUNDLE_CONFIG:-${PROMPT_BUNDLE_ROOT}/config.toml}"
    if [ ! -f "$config_file" ]; then
        printf '%s\n' "$default"
        return 0
    fi
    value="$(awk -F= -v key="$key" '
        $1 ~ "^[[:space:]]*" key "[[:space:]]*$" {
            val=$2
            sub(/^[[:space:]]*/, "", val)
            sub(/[[:space:]]*$/, "", val)
            gsub(/^"|"$/, "", val)
            print val
            exit
        }
    ' "$config_file")"
    if [ -n "$value" ]; then
        printf '%s\n' "$value"
    else
        printf '%s\n' "$default"
    fi
}

# shellcheck source=segments/git.sh
. "${PROMPT_BUNDLE_ROOT}/segments/git.sh"
# shellcheck source=segments/exit_code.sh
. "${PROMPT_BUNDLE_ROOT}/segments/exit_code.sh"

prompt_bundle_install() {
    if [ -n "${BASH_VERSION:-}" ]; then
        case ";${PROMPT_COMMAND:-};" in
            *";prompt_bundle_update;"*) ;;
            *) PROMPT_COMMAND="prompt_bundle_update${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
        esac
    else
        PS1="$PWD \$ "
    fi
}

prompt_bundle_update() {
    prompt_bundle_last_status=$?
    if [ -n "${BASH_VERSION:-}" ]; then
        prompt_bundle_set_ps1
    fi
    return 0
}

prompt_bundle_set_ps1() {
    status="${prompt_bundle_last_status:-0}"
    branch="$(prompt_bundle_git_branch)"
    show_zero="$(prompt_bundle_config_get show_exit_zero true)"
    git_prefix="$(prompt_bundle_config_get git_prefix "(")"
    git_suffix="$(prompt_bundle_config_get git_suffix ")")"
    exit_segment="$(prompt_bundle_exit_segment "$status")"
    parts=""
    if [ -n "$branch" ]; then
        parts="${git_prefix}${branch}${git_suffix}"
    fi
    if [ "$status" -ne 0 ] || [ "$show_zero" = "true" ]; then
        parts="${parts}${exit_segment}"
    fi
    if [ -n "$parts" ]; then
        PS1="${parts} \$ "
    else
        PS1="\$ "
    fi
}
