#!/bin/sh

branch=$(
  git for-each-ref \
    --sort=-committerdate \
    --format='%(refname:short)' \
    refs/heads |
    fzf \
      --height=10 \
      --layout=reverse \
      --border \
      --prompt='branch> '
) || exit

[ -n "$branch" ] || exit

git switch -- "$branch"