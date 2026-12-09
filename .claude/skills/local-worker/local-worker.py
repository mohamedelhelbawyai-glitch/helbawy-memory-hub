#!/usr/bin/env python3
"""Send a bounded task to a local Ollama model with optional safe file writing.

Usage:
  local-worker.py "TASK" [FILE ...]
  local-worker.py --task-file BRIEF.txt [FILE ...]
  some_command | local-worker.py "TASK"

Options:
  -m MODEL          model name (default: $LOCAL_WORKER_MODEL or qwen3.5:9b)
  --think           let the model think first (slower, sometimes better)
  --max N           cap on tokens to generate (default 2048)
  --task-file PATH  read the task/brief from PATH
  --write PATH      write output safely to PATH (refuses empty/BLOCKED:/truncated)
  --strip-fences    strip outer ```...``` fences (default: on with --write)
  --dry-run         with --write, print unified diff without modifying PATH
  --diff            with --write, print unified diff to stderr after writing
  --verify CMD      run shell verification command after writing; rollback on fail
  --retries N       retry fixes via Ollama when --verify fails (0-3, default 0)
  --json            request and validate JSON output
  --system TEXT     override the default system prompt

Exit codes:
  0  success
  2  bad usage or input exceeds token budget
  3  Ollama unreachable or API error
  4  blocked, empty, truncated, invalid JSON, or --verify failed (rolled back)
"""
from __future__ import annotations

import argparse
import difflib
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

HOST = os.environ.get("OLLAMA_HOST_URL", "http://localhost:11434")
CTX = int(os.environ.get("LOCAL_WORKER_CTX", "32768"))
DEFAULT_MODEL = os.environ.get("LOCAL_WORKER_MODEL", "qwen3.5:9b")
MAX_RETRIES = 3
SYSTEM = (
    "You are a precise worker model. Do exactly the task given, using only the "
    "provided input. Be concise. If the input does not contain the answer, say so "
    "plainly instead of guessing. Do not add preamble or closing remarks."
)
_FENCE_RE = re.compile(r"^\s*```[a-zA-Z0-9_+-]*\r?\n(.*?)\r?\n```\s*$", re.DOTALL)


def _parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(add_help=True)
    parser.add_argument("task", nargs="?")
    parser.add_argument("files", nargs="*")
    parser.add_argument("-m", "--model", default=DEFAULT_MODEL)
    parser.add_argument("--think", action="store_true")
    parser.add_argument("--max", type=int, default=2048)
    parser.add_argument("--task-file", default=None)
    parser.add_argument("--write", default=None)
    parser.add_argument(
        "--strip-fences",
        action=argparse.BooleanOptionalAction,
        default=None,
    )
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--diff", action="store_true")
    parser.add_argument("--verify", default=None)
    parser.add_argument("--retries", type=int, default=0)
    parser.add_argument("--json", action="store_true", dest="json_mode")
    parser.add_argument("--system", default=None)
    return parser.parse_args()


def _load_task_and_files(args: argparse.Namespace) -> tuple[str, list[str]]:
    if args.task_file:
        task_text = Path(args.task_file).read_text(encoding="utf-8", errors="replace").strip()
        files = ([args.task] if args.task else []) + list(args.files)
        return task_text, files
    if not args.task:
        raise ValueError("provide a TASK or --task-file")
    return args.task, list(args.files)


def _build_content(task: str, files: list[str]) -> str:
    parts = []
    for path in files:
        text = Path(path).read_text(encoding="utf-8", errors="replace")
        parts.append(f"=== FILE: {path} ===\n{text}")
    if not files and not sys.stdin.isatty():
        parts.append(f"=== INPUT ===\n{sys.stdin.read()}")
    return task if not parts else f"{task}\n\n" + "\n\n".join(parts)


def _check_budget(content: str, system: str, max_tokens: int) -> bool:
    est = int(len(content) / 3.5) + len(system) // 4
    budget = CTX - max_tokens - 256
    if est > budget:
        print(
            f"local-worker: input too large (~{est} tokens, budget {budget}). "
            "Split it into smaller chunks.",
            file=sys.stderr,
        )
        return False
    return True


def _resolve_model(requested: str) -> str | None:
    req = urllib.request.Request(f"{HOST}/api/tags")
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.load(resp)
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError):
        return None
    names = [m.get("name", "") for m in data.get("models", []) if m.get("name")]
    if requested in names:
        return requested
    colon_matches = [n for n in names if n.startswith(f"{requested}:")]
    if colon_matches:
        latest = f"{requested}:latest"
        return latest if latest in colon_matches else colon_matches[0]
    prefix_matches = [n for n in names if n.startswith(requested)]
    return prefix_matches[0] if prefix_matches else None


def _post_chat(
    model: str,
    messages: list[dict[str, str]],
    think: bool,
    max_tokens: int,
    json_mode: bool,
) -> dict:
    body: dict[str, object] = {
        "model": model,
        "messages": messages,
        "stream": False,
        "think": think,
        "keep_alive": "10m",
        "options": {"temperature": 0.2, "num_predict": max_tokens},
    }
    if json_mode:
        body["format"] = "json"
    req = urllib.request.Request(
        f"{HOST}/api/chat",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=900) as resp:
        return json.load(resp)


def _call_ollama(
    model: str,
    messages: list[dict[str, str]],
    think: bool,
    max_tokens: int,
    json_mode: bool,
) -> tuple[str, int, int, str, float]:
    t0 = time.time()
    active_model = model
    try:
        res = _post_chat(active_model, messages, think, max_tokens, json_mode)
    except urllib.error.HTTPError as e:
        err_body = e.read().decode(errors="replace")[:300]
        if e.code == 404:
            resolved = _resolve_model(active_model)
            if resolved and resolved != active_model:
                print(
                    f"[local-worker: resolved '{active_model}' -> '{resolved}']",
                    file=sys.stderr,
                )
                active_model = resolved
                try:
                    res = _post_chat(active_model, messages, think, max_tokens, json_mode)
                except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError) as retry_err:
                    raise RuntimeError(f"Ollama error after model resolve: {retry_err}") from retry_err
            else:
                raise RuntimeError(f"Ollama error {e.code}: {err_body}") from e
        else:
            raise RuntimeError(f"Ollama error {e.code}: {err_body}") from e
    except (urllib.error.URLError, TimeoutError) as e:
        raise RuntimeError(f"cannot reach Ollama at {HOST} ({e}). Is the app running?") from e

    content = res.get("message", {}).get("content", "").strip()
    pe = int(res.get("prompt_eval_count", 0))
    ev = int(res.get("eval_count", 0))
    return content, pe, ev, active_model, time.time() - t0


def _strip_outer_fences(text: str) -> str:
    match = _FENCE_RE.match(text)
    return match.group(1) if match else text


def _log_stats(model: str, pe: int, ev: int, elapsed: float, max_tokens: int) -> None:
    note = " (hit --max; output may be cut off)" if ev >= max_tokens else ""
    print(f"[local-worker: {model}, in {pe} tok, out {ev} tok, {elapsed:.1f}s{note}]", file=sys.stderr)


def _validate_output(
    text: str,
    ev: int,
    max_tokens: int,
    json_mode: bool,
    for_write: bool,
) -> str | None:
    if not text.strip():
        return "empty model output"
    if text.lstrip().startswith("BLOCKED:"):
        return text.strip()
    if for_write and ev >= max_tokens:
        return f"output hit --max ({max_tokens} tokens); refusing partial write"
    if json_mode:
        try:
            json.loads(text)
        except json.JSONDecodeError as e:
            return f"invalid JSON output: {e}"
    return None


def _unified_diff(old_text: str, new_text: str, path: Path) -> str:
    lines = difflib.unified_diff(
        old_text.splitlines(keepends=True),
        new_text.splitlines(keepends=True),
        fromfile=f"a/{path}",
        tofile=f"b/{path}",
    )
    return "".join(lines)


def _restore_file(path: Path, existed: bool, original_text: str) -> None:
    if existed:
        path.write_text(original_text, encoding="utf-8")
    elif path.exists():
        path.unlink()


def _write_target(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    content = text if text.endswith("\n") else f"{text}\n"
    path.write_text(content, encoding="utf-8")


def _run_verify(cmd: str) -> tuple[int, str]:
    proc = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    combined = (proc.stdout + "\n" + proc.stderr).strip()
    return proc.returncode, combined


def _handle_write_flow(
    args: argparse.Namespace,
    messages: list[dict[str, str]],
    active_model: str,
    text: str,
) -> int:
    target = Path(args.write)
    existed = target.exists()
    original = target.read_text(encoding="utf-8", errors="replace") if existed else ""
    formatted = text if text.endswith("\n") else f"{text}\n"
    diff_text = _unified_diff(original, formatted, target)

    if args.dry_run:
        print(diff_text or "(no changes)")
        return 0

    _write_target(target, text)
    if args.diff:
        print(diff_text or "(no changes)", file=sys.stderr)

    if not args.verify:
        print(f"Wrote {target}")
        return 0

    for attempt in range(args.retries + 1):
        code, output = _run_verify(args.verify)
        if code == 0:
            print(f"Wrote {target} (verify passed)")
            return 0

        print(f"[local-worker: verify failed (exit {code}, attempt {attempt + 1}/{args.retries + 1})]", file=sys.stderr)
        if attempt >= args.retries:
            _restore_file(target, existed, original)
            print(f"local-worker: rolled back {target} after verify failure:\n{output[-2000:]}", file=sys.stderr)
            return 4

        messages.append({"role": "assistant", "content": text})
        messages.append({
            "role": "user",
            "content": (
                f"Verification command `{args.verify}` failed (exit {code}):\n"
                f"{output[-3000:]}\n\n"
                "Return ONLY the complete fixed file content, no explanation."
            ),
        })
        try:
            raw, pe, ev, active_model, elapsed = _call_ollama(
                active_model, messages, args.think, args.max, args.json_mode
            )
        except RuntimeError as e:
            _restore_file(target, existed, original)
            print(f"local-worker: {e}", file=sys.stderr)
            return 3
        _log_stats(active_model, pe, ev, elapsed, args.max)
        strip = args.strip_fences if args.strip_fences is not None else True
        text = _strip_outer_fences(raw).strip() if strip else raw
        err = _validate_output(text, ev, args.max, args.json_mode, for_write=True)
        if err:
            _restore_file(target, existed, original)
            print(f"local-worker: {err}", file=sys.stderr)
            return 4
        _write_target(target, text)
        if args.diff:
            new_formatted = text if text.endswith("\n") else f"{text}\n"
            print(_unified_diff(original, new_formatted, target) or "(no changes)", file=sys.stderr)

    return 4


def main() -> int:
    args = _parse_args()
    if args.retries < 0 or args.retries > MAX_RETRIES:
        print(f"local-worker: --retries must be between 0 and {MAX_RETRIES}", file=sys.stderr)
        return 2
    if args.verify and not args.write:
        print("local-worker: --verify requires --write", file=sys.stderr)
        return 2
    if (args.dry_run or args.diff) and not args.write:
        print("local-worker: --dry-run and --diff require --write", file=sys.stderr)
        return 2

    try:
        task, files = _load_task_and_files(args)
        content = _build_content(task, files)
    except (ValueError, OSError) as e:
        print(f"local-worker: {e}", file=sys.stderr)
        return 2

    system_prompt = args.system if args.system is not None else SYSTEM
    if not _check_budget(content, system_prompt, args.max):
        return 2

    messages = [
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": content},
    ]
    try:
        raw, pe, ev, active_model, elapsed = _call_ollama(
            args.model, messages, args.think, args.max, args.json_mode
        )
    except RuntimeError as e:
        print(f"local-worker: {e}", file=sys.stderr)
        return 3

    _log_stats(active_model, pe, ev, elapsed, args.max)
    strip = args.strip_fences if args.strip_fences is not None else bool(args.write)
    text = _strip_outer_fences(raw).strip() if strip else raw

    err = _validate_output(text, ev, args.max, args.json_mode, for_write=bool(args.write and not args.dry_run))
    if err:
        print(f"local-worker: {err}", file=sys.stderr)
        return 4

    if args.write:
        return _handle_write_flow(args, messages, active_model, text)

    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
