#!/bin/bash
for t in "$@"; do sed -i '' "s/^- \[ \] $t /- [X] $t /" /Users/mohamedkhaledmohamedel-helbawy/Desktop/Projects/helbawy-memory-hub/specs/004-goals/tasks.md; done
grep -c '^- \[X\]' /Users/mohamedkhaledmohamedel-helbawy/Desktop/Projects/helbawy-memory-hub/specs/004-goals/tasks.md
