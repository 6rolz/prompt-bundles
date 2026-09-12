# shellcheck shell=bash
# Git branch segment for the prompt renderer.
prompt_bundle_git_branch() {
    if ! command -v git >/dev/null 2>&1; then
        return 0
    fi
    branch="$(git symbolic-ref --short HEAD 2>/dev/null)" || branch=""
    if [ -z "$branch" ]; then
        branch="$(git rev-parse --short HEAD 2>/dev/null)" || branch=""
    fi
    if [ -n "$branch" ]; then
        printf '%s' "$branch"
    fi
}
