#!/usr/bin/env bash

set -eu

repo_root="${1:-/tmp/codediff-minimal-repo}"

rm -rf "$repo_root"
mkdir -p "$repo_root"
cd "$repo_root"

git init -q
git config user.name "CodeDiff Demo"
git config user.email "codediff-demo@example.com"

{
  printf '%s\n' 'local M = {}' ''
  printf '%s\n' 'M.values = {}' ''
  for i in $(seq 1 40); do
    printf 'M.values[%d] = %d\n' "$i" "$i"
  done
  printf '%s\n' ''
  printf '%s\n' 'function M.sum(a, b)' '  local total = a + b' '  return total' 'end' ''
  for i in $(seq 41 80); do
    printf 'M.values[%d] = %d\n' "$i" "$i"
  done
  printf '%s\n' '' 'return M'
} > sample.lua

printf '%s\n' \
  '# codediff demo repo' \
  '' \
  '- Open explorer with :CodeDiff' \
  '- Select sample.lua' \
  '- Use zM / zR to verify diff folds' \
  > README.md

git add sample.lua README.md
git commit -q -m "Initial commit"

{
  printf '%s\n' 'local M = {}' ''
  printf '%s\n' 'M.values = {}' ''
  for i in $(seq 1 40); do
    printf 'M.values[%d] = %d\n' "$i" "$i"
  done
  printf '%s\n' ''
  printf '%s\n' \
    'function M.sum(a, b)' \
    '  local total = a + b' \
    '  if total < 0 then' \
    '    return 0' \
    '  end' \
    '  return total' \
    'end' \
    ''
  for i in $(seq 41 80); do
    printf 'M.values[%d] = %d\n' "$i" "$i"
  done
  printf '%s\n' '' 'return M'
} > sample.lua

printf '%s\n' \
  '# codediff demo repo' \
  '' \
  '- Open explorer with :CodeDiff' \
  '- Select sample.lua' \
  '- Use zM / zR to verify diff folds' \
  '' \
  '- README.md is also modified so the file list is non-trivial' \
  > README.md

printf '%s\n' "$repo_root"
