#!/usr/bin/env bash
# Closed-loop Build -> Boot -> Log -> Revert harness (Linux / macOS / Steam Deck)
set -euo pipefail

WORKDIR=""
BUILD_CMD=""
RUN_CMD=""
PATCH_CMD=""
TIMEOUT_SEC=15
MAX_ITER=5
GIT_CHECKPOINT=0
REVERT_ON_REGRESS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --workdir) WORKDIR="$2"; shift 2 ;;
    --build) BUILD_CMD="$2"; shift 2 ;;
    --run) RUN_CMD="$2"; shift 2 ;;
    --patch) PATCH_CMD="$2"; shift 2 ;;
    --timeout) TIMEOUT_SEC="$2"; shift 2 ;;
    --max-iter) MAX_ITER="$2"; shift 2 ;;
    --git-checkpoint) GIT_CHECKPOINT=1; shift ;;
    --revert-on-regress) REVERT_ON_REGRESS=1; shift ;;
    -h|--help)
      echo "Usage: ./scripts/auto-loop.sh --workdir DIR --build CMD --run CMD [--patch CMD] [--timeout 15] [--max-iter 5] [--git-checkpoint] [--revert-on-regress]"
      exit 0 ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

[[ -n "$WORKDIR" && -d "$WORKDIR" ]] || { echo "Error: invalid --workdir" >&2; exit 1; }
[[ -n "$BUILD_CMD" && -n "$RUN_CMD" ]] || { echo "Error: --build and --run are required" >&2; exit 1; }
WORKDIR="$(cd "$WORKDIR" && pwd)"

if command -v timeout >/dev/null 2>&1; then
  TIMEOUT_BIN="timeout"
elif command -v gtimeout >/dev/null 2>&1; then
  TIMEOUT_BIN="gtimeout"
else
  echo "Error: neither 'timeout' nor 'gtimeout' found (on macOS: brew install coreutils)." >&2
  exit 1
fi

if [[ "$REVERT_ON_REGRESS" -eq 1 && -d "$WORKDIR/.git" ]] && command -v git >/dev/null 2>&1; then
  if [[ -n "$(cd "$WORKDIR" && git status --porcelain)" ]]; then
    echo "Error: refusing --revert-on-regress on a dirty git working tree. Commit or stash changes first." >&2
    exit 1
  fi
fi

LOGDIR="$WORKDIR/_auto_loop_logs"
mkdir -p "$LOGDIR"
printf '*\n' > "$LOGDIR/.gitignore"
STATE_JSON="$LOGDIR/state.json"

write_state() {
  local iter="$1" status="$2" action="$3" code="$4" logf="$5"
  python3 - "$STATE_JSON" "$iter" "$status" "$action" "$code" "$logf" <<'PY'
import json, sys, pathlib
out, it, st, act, code, logf = sys.argv[1:]
tail = []
p = pathlib.Path(logf)
if p.exists():
    tail = p.read_text(encoding="utf-8", errors="replace").splitlines()[-40:]
pathlib.Path(out).write_text(json.dumps({
    "iteration": int(it), "status": st, "next_action": act,
    "exit_code": int(code) if code != "" else None,
    "log": str(p), "error_tail": tail
}, indent=2), encoding="utf-8")
PY
}

checkpoint() {
  [[ ( "$GIT_CHECKPOINT" -eq 1 || "$REVERT_ON_REGRESS" -eq 1 ) && -d "$WORKDIR/.git" ]] || return 0
  command -v git >/dev/null 2>&1 || return 0
  (cd "$WORKDIR" && git add -A >/dev/null && git commit -m "auto-loop checkpoint: iter $1 ($2)" --allow-empty >/dev/null) || true
}

revert_last() {
  [[ "$REVERT_ON_REGRESS" -eq 1 && -d "$WORKDIR/.git" ]] || return 0
  command -v git >/dev/null 2>&1 || return 0
  (cd "$WORKDIR" && git reset --hard HEAD >/dev/null) || true
}

# Baseline checkpoint before iteration 1
checkpoint 0 "BASELINE"

for i in $(seq 1 "$MAX_ITER"); do
  BUILD_LOG="$LOGDIR/iter${i}_build.log"
  BOOT_LOG="$LOGDIR/iter${i}_boot.log"

  rc=0
  (cd "$WORKDIR" && bash -c "$BUILD_CMD") >"$BUILD_LOG" 2>&1 || rc=$?
  if [[ "$rc" -ne 0 ]]; then
    write_state "$i" "BUILD_FAILED" "FIX_BUILD" "$rc" "$BUILD_LOG"
    [[ "$i" -gt 1 ]] && revert_last
    if [[ -n "$PATCH_CMD" && "$i" -lt "$MAX_ITER" ]]; then
      if ! (cd "$WORKDIR" && RR_STATE_JSON="$STATE_JSON" bash -c "$PATCH_CMD"); then
        echo "PatchCommand failed. Aborting loop." >&2
        exit 5
      fi
      continue
    fi
    exit 2
  fi

  checkpoint "$i" "BUILD_PASSED"

  set +e
  (cd "$WORKDIR" && "$TIMEOUT_BIN" "${TIMEOUT_SEC}s" bash -c "$RUN_CMD") >"$BOOT_LOG" 2>&1
  RC=$?
  set -e

  if [[ "$RC" -eq 124 ]]; then
    checkpoint "$i" "BOOT_TIMEOUT_ALIVE"
    write_state "$i" "BOOT_TIMEOUT_ALIVE" "VISUAL_VERIFY" "0" "$BOOT_LOG"
    exit 0
  elif [[ "$RC" -eq 0 ]]; then
    checkpoint "$i" "BOOT_EXITED_CLEAN"
    write_state "$i" "BOOT_EXITED_CLEAN" "VERIFY_RESULT" "0" "$BOOT_LOG"
    exit 0
  else
    write_state "$i" "BOOT_CRASHED" "FIX_CRASH_OR_STUB" "$RC" "$BOOT_LOG"
    if [[ -n "$PATCH_CMD" && "$i" -lt "$MAX_ITER" ]]; then
      if ! (cd "$WORKDIR" && RR_STATE_JSON="$STATE_JSON" bash -c "$PATCH_CMD"); then
        echo "PatchCommand failed. Aborting loop." >&2
        exit 5
      fi
      continue
    fi
    exit 3
  fi
done

write_state "$MAX_ITER" "FALLBACK_RECOMMENDED" "OFFER_EMULATOR_FALLBACK" "4" "$LOGDIR/iter${MAX_ITER}_boot.log"
exit 4
