#!/usr/bin/env bash

set -euo pipefail

script="$(dirname "$(realpath "$0")")/git-cleanup-merged-branches.sh"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

sed '$d' "$script" >"$work/lib.sh"
export MAIN_BRANCH=main

git init -q -b main "$work/repo"
cd "$work/repo"
git config user.email t@t
git config user.name t
git -c commit.gpgsign=false commit -q --allow-empty -m init
git branch old
git branch in-worktree
git worktree add -q "$work/wt" in-worktree

# shellcheck source=/dev/null
source "$work/lib.sh"
confirm_deletion() { return 0; }

process_branches_merged_into_main >/dev/null

remaining="$(git branch --format='%(refname:short)' | sort | tr '\n' ' ')"
expected="in-worktree main "
if [ "$remaining" != "$expected" ]; then
	echo "FAIL: remaining branches '$remaining', expected '$expected'" >&2
	exit 1
fi
echo "ok"
