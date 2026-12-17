#!/usr/bin/env bash
# sync — همگام‌سازی با هر دو ریموت (origin و central)
set -euo pipefail
if ! ref=$(git symbolic-ref --quiet HEAD); then
    echo "Switch to a local branch before syncing." >&2
    exit 1
fi

changes=$(git status --porcelain --untracked-files=normal)
if [[ -n $changes ]]; then
    echo "Commit or stash worktree changes before syncing." >&2
    exit 1
fi

remotes=(origin central)
for remote in "${remotes[@]}"; do
    remote_head=$(git ls-remote --heads "$remote" "$ref")
    if [[ -n $remote_head ]]; then
        git pull --ff-only --no-rebase "$remote" "$ref"
    fi
done

# Pin both pushes to the same commit, including when creating a remote branch.
commit=$(git rev-parse --verify HEAD)
status=0
for remote in "${remotes[@]}"; do
    if ! git push --no-follow-tags "$remote" "$commit:$ref"; then
        printf 'Push to %s failed for %s.\n' "$remote" "$ref" >&2
        status=1
    fi
done
if (( status != 0 )); then
    exit "$status"
fi
echo "SYNC_OK"
