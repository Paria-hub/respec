#!/usr/bin/env python3
"""
Golden Oracle differential trace comparator (RECOMP track).
Compares a reference emulator trace (JSONL) against a recompiled binary trace (JSONL)
and outputs ONLY the exact first divergence to save AI tokens.

Each JSONL line is a JSON object, e.g.:
  {"step": 1, "fn": "0x00104A20", "regs": {"v0": "0x0", "a0": "0x1"}}
"""
from __future__ import annotations

import json
import sys
from pathlib import Path


def load_jsonl(path: Path) -> list[dict]:
    rows = []
    with path.open("r", encoding="utf-8") as f:
        for line_no, raw in enumerate(f, start=1):
            raw = raw.strip()
            if not raw:
                continue
            try:
                rows.append(json.loads(raw))
            except json.JSONDecodeError as exc:
                raise SystemExit(json.dumps({
                    "status": "PARSE_ERROR",
                    "file": str(path),
                    "line": line_no,
                    "error": str(exc),
                }))
    return rows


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
    oracle_rows = load_jsonl(oracle_path)
    recomp_rows = load_jsonl(recomp_path)

    limit = min(len(oracle_rows), len(recomp_rows))
    for i in range(limit):
        diffs = diff_dicts(oracle_rows[i], recomp_rows[i])
        if diffs:
            print(json.dumps({
                "status": "DIVERGED",
                "index": i,
                "oracle_fn": oracle_rows[i].get("fn"),
                "recomp_fn": recomp_rows[i].get("fn"),
                "diff_count": len(diffs),
                "first_diffs": diffs[:10],
            }, indent=2))
            return 2

    if len(oracle_rows) != len(recomp_rows):
        print(json.dumps({
            "status": "LENGTH_MISMATCH",
            "oracle_steps": len(oracle_rows),
            "recomp_steps": len(recomp_rows),
            "last_matched_fn": oracle_rows[limit - 1].get("fn") if limit else None,
        }, indent=2))
        return 3

    print(json.dumps({
        "status": "MATCH",
        "steps_compared": limit,
    }, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
