#!/usr/bin/env bash
# Downloads the numbers this repository has into the folder $1: the ones on the public page, and languages that
# were measured on main since. Run it from the repository root.
set -euo pipefail
to=$(mkdir -p "$1" && cd "$1" && pwd)
main=$(gh api "repos/$GH_REPO" --jq .default_branch)
for card in fighters/*/fighter.json; do
  lang=$(basename "$(dirname "$card")")
  # Not from pull requests or other branches: nobody has read that code yet.
  MAIN=$main gh api "repos/$GH_REPO/actions/artifacts?name=numbers-$lang&per_page=50" --jq \
    '[.artifacts[] | select((.expired | not) and .workflow_run.head_branch == env.MAIN and .workflow_run.head_repository_id == .workflow_run.repository_id)]
     | sort_by(.created_at) | reverse | .[:3][].workflow_run.id' |
  while read -r run; do
    gh run download "$run" -n "numbers-$lang" -D "$to/$lang-$run" < /dev/null && mv "$to/$lang-$run/$lang.json" "$to/$lang-$run.json" || echo "$lang from run $run could not be read, skipped" >&2
  done
done
# The page keeps the numbers it shows in the one file in data/. Everything older is gone from GitHub after a while.
if page=$(gh api "repos/$GH_REPO/contents/data?ref=gh-pages" --jq '.[] | select(.name | endswith(".json")) | .path' | head -1) && [ -n "$page" ]; then
  gh api "repos/$GH_REPO/contents/$page?ref=gh-pages" -H 'Accept: application/vnd.github.raw' > "$to/page.json"
else
  echo 'No numbers on the public page yet.' >&2
fi
