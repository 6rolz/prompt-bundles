# shellcheck shell=bash
# Interactive bash entry point. Source this from ~/.bashrc.
if [ -n "${BASH_VERSION:-}" ]; then
    PROMPT_BUNDLE_ROOT="${PROMPT_BUNDLE_ROOT:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)}"
    export PROMPT_BUNDLE_ROOT
    # shellcheck source=prompt.sh
    . "${PROMPT_BUNDLE_ROOT}/prompt.sh"
    prompt_bundle_install
fi
