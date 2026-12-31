#!/usr/bin/env python3
"""
Golden Oracle differential trace comparator (RECOMP track).
Streams both reference emulator and recompiled binary JSONL traces line-by-line
and outputs ONLY the exact first divergence to save memory and AI tokens.

Each JSONL line must be a JSON object, e.g.:
  {"step": 1, "fn": "0x00104A20", "regs": {"v0": "0x0", "a0": "0x1"}}
"""
from __future__ import annotations

import itertools
import json
import sys
from pathlib import Path
from typing import Iterator


def iter_jsonl(path: Path) -> Iterator[dict]:
    with path.open("r", encoding="utf-8") as f:
        for line_no, raw in enumerate(f, start=1):
            raw = raw.strip()
            if not raw:
                continue
            try:
                obj = json.loads(raw)
            except json.JSONDecodeError as exc:
                raise SystemExit(json.dumps({
                    "status": "PARSE_ERROR",
                    "file": str(path),
                    "line": line_no,
                    "error": str(exc),
                }))
            if not isinstance(obj, dict):
                raise SystemExit(json.dumps({
                    "status": "PARSE_ERROR",
                    "file": str(path),
                    "line": line_no,
                    "error": f"Expected JSON object, got {type(obj).__name__}",
                }))
            yield obj


def diff_dicts(oracle: dict, recomp: dict, prefix: str = "") -> list[dict]:
    diffs = []
    for key in sorted(set(oracle.keys()) | set(recomp.keys())):
        full_key = f"{prefix}{key}"
        if key not in oracle:
            diffs.append({"field": full_key, "oracle": "<missing>", "recomp": recomp[key]})
        elif key not in recomp:
            diffs.append({"field": full_key, "oracle": oracle[key], "recomp": "<missing>"})
        elif isinstance(oracle[key], dict) and isinstance(recomp[key], dict):
            diffs.extend(diff_dicts(oracle[key], recomp[key], prefix=f"{full_key}."))
        elif oracle[key] != recomp[key]:
            diffs.append({"field": full_key, "oracle": oracle[key], "recomp": recomp[key]})
    return diffs


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("Usage: python oracle-diff.py <oracle.jsonl> <recomp.jsonl>", file=sys.stderr)
        return 1

    oracle_path = Path(argv[1])
    recomp_path = Path(argv[2])

    matched = 0
    last_matched_fn = None
    for index, (o_row, r_row) in enumerate(itertools.zip_longest(iter_jsonl(oracle_path), iter_jsonl(recomp_path))):
        if o_row is None or r_row is None:
            oracle_steps = matched + (1 if o_row is not None else 0)
            recomp_steps = matched + (1 if r_row is not None else 0)
            if o_row is not None:
                oracle_steps += sum(1 for _ in iter_jsonl_tail(oracle_path, oracle_steps))
            if r_row is not None:
                recomp_steps += sum(1 for _ in iter_jsonl_tail(recomp_path, recomp_steps))
            print(json.dumps({
                "status": "LENGTH_MISMATCH",
                "oracle_steps": oracle_steps,
                "recomp_steps": recomp_steps,
                "last_matched_fn": last_matched_fn,
            }, indent=2))
            return 3

        diffs = diff_dicts(o_row, r_row)
        if diffs:
            print(json.dumps({
                "status": "DIVERGED",
                "index": index,
                "oracle_fn": o_row.get("fn"),
                "recomp_fn": r_row.get("fn"),
                "diff_count": len(diffs),
                "first_diffs": diffs[:10],
            }, indent=2))
            return 2

        matched += 1
        last_matched_fn = o_row.get("fn")

    print(json.dumps({
        "status": "MATCH",
        "steps_compared": matched,
    }, indent=2))
    return 0


def iter_jsonl_tail(path: Path, skip: int) -> Iterator[dict]:
    for idx, row in enumerate(iter_jsonl(path)):
        if idx >= skip:
            yield row


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
