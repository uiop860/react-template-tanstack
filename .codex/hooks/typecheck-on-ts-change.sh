#!/usr/bin/env sh

payload=$(cat)

changed_paths=""
if [ -n "$payload" ]; then
  changed_paths=$(printf '%s' "$payload" | grep -Eo '[^"[:space:]]+\.tsx?' || true)
fi

if [ -z "$changed_paths" ]; then
  changed_paths=$(git diff --name-only HEAD 2>/dev/null | grep -E '\.tsx?$' || true)
fi

if [ -z "$changed_paths" ]; then
  exit 0
fi

echo "TypeScript change detected; running npm run typecheck."
npm run typecheck
