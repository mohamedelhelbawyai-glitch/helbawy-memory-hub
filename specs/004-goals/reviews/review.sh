#!/bin/zsh
# Usage: review.sh <model> <brief-file> <output-file>
# Runs an Antigravity (agy) reviewer read-only (plan mode) from the project root.
cd "$(dirname "$0")/../../.." || exit 1
agy --model "$1" --mode plan --print-timeout 900s -p "$(cat "$2")" > "$3" 2>&1
code=$?
echo "exit=$code bytes=$(wc -c < "$3")"
exit $code
