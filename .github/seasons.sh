#!/usr/bin/env bash
# Downloads the seasons this repository has into the folder $1, one file each.
# GitHub deletes them after 90 days, so the season on the public page is there too.
set -euo pipefail
mkdir -p "$1"; cd "$1"
gh api "repos/$GH_REPO/actions/artifacts?name=season&per_page=10" --jq \
  '.artifacts[] | select((.expired | not) and .workflow_run.head_repository_id == .workflow_run.repository_id) | .workflow_run.id' > runs
for run in $(cat runs); do
  gh run download "$run" -n season -D "$run" && mv "$run/docs/data/season.json" "$run.json" || echo "$run: could not be read, skipped"
done
gh api "repos/$GH_REPO/contents/data/season.json?ref=gh-pages" -H 'Accept: application/vnd.github.raw' > page.json || { rm -f page.json; echo 'No season on the public page yet.'; }
