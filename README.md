# prompt-bundles

A small modular prompt for bash with a POSIX sh fallback. The prompt is assembled from segment files, so git and exit-code handling can be changed without editing the entry hook.

## Quick start

```bash
git clone https://github.com/6rolz/prompt-bundles.git ~/.prompt-bundles
printf '\n[ -f ~/.prompt-bundles/.bashrc ] && . ~/.prompt-bundles/.bashrc\n' >> ~/.bashrc
exec bash
```

A prompt with a clean tree and successful command looks like:

```text
~/src/api (main) [0] $
```

A failed command adds the exit status:

```text
~/src/api (main) [130] $
```

## What the prompt shows

- Current git branch when inside a repository.
- Short commit hash when HEAD is detached.
- Exit status of the previous command, controlled by `show_exit_zero`.
- A plain `$ ` prompt when no segment produces text.

## Configuration

Edit `config.toml` to change the wrappers or zero-status behaviour. Set `PROMPT_BUNDLE_CONFIG` to load a different TOML file.

```toml
[prompt]
git_prefix = "("
git_suffix = ")"
show_exit_zero = true
exit_prefix = "["
exit_suffix = "]"
```

## How it works

`.bashrc` exports `PROMPT_BUNDLE_ROOT`, sources `prompt.sh`, and registers `prompt_bundle_update` through `PROMPT_COMMAND`. The renderer calls `segments/git.sh` and `segments/exit_code.sh`, then builds `PS1` from the returned strings. If `prompt.sh` is sourced by a shell without `PROMPT_COMMAND`, it sets a simple static fallback prompt instead.

## Compatibility

- Bash 4 or newer for `PROMPT_COMMAND` updates.
- POSIX sh receives a static fallback prompt.
- Git is optional; without it the branch segment stays empty.
- No network access is used at load time.

## Layout

```text
.bashrc              entry hook for interactive bash
prompt.sh            renderer and config reader
segments/git.sh      branch and detached-head lookup
segments/exit_code.sh exit status formatting
config.toml          prompt wrappers and zero-status switch
tests/run.sh         local smoke tests
```

## Development and tests

Run the smoke tests before changing the renderer:

```bash
bash tests/run.sh
```

The tests check config fallbacks, exit formatting, branch lookup in a temporary repository, and hook installation. They do not use the network and do not require shellcheck.

## Limits

The prompt is synchronous, so it calls git on every prompt. That is fine for small repositories; very large worktrees may prefer a cached branch value. The fallback prompt is intentionally static and does not track directory changes.
