#!/bin/bash
# usage (from repo root): q.sh <task-id> <brief-name> <target> <verify-cmd or ""> <max> [files...]
cd /Users/mohamedkhaledmohamedel-helbawy/Desktop/Projects/helbawy-memory-hub
B=specs/004-goals/reviews/qwen_briefs; LOG=specs/004-goals/reviews/qwen_usage.log
id=$1; brief=$B/$2; target=$3; verify=$4; max=$5; shift 5
args=(--task-file "$brief" --write "$target" --diff --retries 1 --max "$max")
[ -n "$verify" ] && args+=(--verify "$verify")
echo "### $id $target" >> $LOG
python3 .claude/skills/local-worker/local-worker.py "${args[@]}" "$@" > $B/drafts/last.out 2> >(tee -a $LOG > $B/drafts/last.log)
rc=$?
wait; sleep 1
cat $B/drafts/last.log $B/drafts/last.out | grep -E "^\[local-worker|^Wrote|^local-worker|BLOCKED|rolled|truncat" | tail -6
echo "exit=$rc"
