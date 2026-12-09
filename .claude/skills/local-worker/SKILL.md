---
name: local-worker
description: Hand bounded coding, boilerplate drafting, file updates, verification retries, log digests, summaries, and JSON extraction to the local qwen3.5 model via Ollama, so bulk work stays local and off Claude tokens.
---

# Local worker (Ollama, qwen3.5)

Goal: save Claude tokens. A local model on this Mac (Apple M5, 16 GB, `qwen3.5:9b`, 32k context) handles bulk reading, JSON extraction, boilerplate/code file creation, and `--verify` fix retries locally.

## How to call

```bash
python3 .claude/skills/local-worker/local-worker.py "TASK" path/to/file [more files]
some_command 2>&1 | python3 .claude/skills/local-worker/local-worker.py "TASK"

# Write directly to a target file with safe validation & verify-with-rollback:
python3 .claude/skills/local-worker/local-worker.py \
  --task-file brief.txt \
  --write lib/features/notes/domain/entities/note_type.dart \
  --diff \
  --verify "flutter analyze lib/features/notes/domain/entities/note_type.dart" \
  --retries 1 \
  --max 4096 \
  lib/features/certificates/domain/entities/certificate_type.dart
```

Options:
- `-m MODEL`: Ollama model (default: `$LOCAL_WORKER_MODEL` or `qwen3.5:9b`). Automatically resolves untagged aliases (e.g. `qwen3.5` -> `qwen3.5:9b`) via `/api/tags` on 404.
- `--think`: enable thinking mode (slower, helpful for trickier code/extraction).
- `--max N`: output token cap (default `2048`; raise to `4096`–`8192` for full Dart files).
- `--task-file PATH`: load a structured brief from `PATH` instead of passing a huge inline CLI string.
- `--write PATH`: write output to `PATH` (creates parent dirs). Refuses to write if empty, `BLOCKED:`, or truncated (`eval_count >= --max`). Strips outer markdown fences by default (`--no-strip-fences` to keep).
- `--dry-run`: with `--write`, print unified diff without modifying `PATH`.
- `--diff`: with `--write`, print unified diff to stderr after writing.
- `--verify CMD` & `--retries N` (`0`–`3`): run `CMD` after writing; on failure, feed errors back to Ollama up to `N` retries; if still failing, restore the original file (or delete newly created file) and exit `4`.
- `--json`: enable Ollama JSON mode and validate JSON before returning.
- `--system TEXT`: override the default system prompt.

Exit codes: `0` success, `2` bad usage / input over token budget, `3` Ollama unreachable / API error, `4` `BLOCKED:`, empty, truncated, invalid JSON, or `--verify` failed (rolled back).

## When to delegate

Good fits:
- Long logs, test output, build output -> errors and causes
- Boilerplate, models, DTOs, mappers, repository impls, test skeletons, and doc drafts copied from a pattern file (use `--write` + `--verify` + `--retries 1`)
- Structured field extraction (`--json`)
- Summaries and diffs

Do it yourself instead when:
- The input is tiny (under ~1k tokens) and a one-line direct edit is faster
- Cross-cutting architecture, ambiguous requirements, or subtle security/concurrency logic

## Rules

- Input limit is ~28k tokens (`CTX - --max - 256`). Split larger inputs into chunks.
- Always attach an existing pattern file when generating Dart/test code with `--write`.
- Exit code `3` means Ollama is unreachable (`http://localhost:11434` blocked in sandbox or Ollama app stopped).
- Everything stays local on this machine; nothing is sent to a cloud service.
- This is a shell call, not a subagent, so the subagent-approval rule does not apply.

## Agentic option (use rarely)

```bash
ollama launch claude --model qwen3.5:9b --yes -- -p "TASK"
```

A 9B model is unreliable at multi-step tool use, so prefer `local-worker.py --write --verify --retries 1`.
