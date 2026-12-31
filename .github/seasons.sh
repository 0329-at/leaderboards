#!/usr/bin/env bash
# Downloads the numbers this repository has into the folder $1: whole seasons, and languages that were
# measured on main since. Those are there even when their run was cancelled or failed later on.
# GitHub deletes them after a while, so the season on the public page is there too.
set -euo pipefail
mkdir -p "$1"; cd "$1"
gh api "repos/$GH_REPO/actions/artifacts?name=season&per_page=10" --jq \
  '.artifacts[] | select((.expired | not) and .workflow_run.head_repository_id == .workflow_run.repository_id) | "\(.workflow_run.id) season"' > found
main=$(gh api "repos/$GH_REPO" --jq .default_branch)
MAIN=$main gh api "repos/$GH_REPO/actions/artifacts?per_page=100" --jq \
  '[.artifacts[] | select((.expired | not) and (.name | startswith("numbers-")) and .workflow_run.head_branch == env.MAIN and .workflow_run.head_repository_id == .workflow_run.repository_id)]
   | group_by(.name)[] | sort_by(.created_at) | reverse | .[:3][] | "\(.workflow_run.id) \(.name)"' >> found
while read -r run name; do
  gh run download "$run" -n "$name" -D "$run-$name" < /dev/null && mv "$(find "$run-$name" -name '*.json')" "$run-$name.json" || echo "$run $name: could not be read, skipped" >&2
done < found
gh api "repos/$GH_REPO/contents/data/season.json?ref=gh-pages" -H 'Accept: application/vnd.github.raw' > page.json || { rm -f page.json; echo 'No season on the public page yet.' >&2; }
