#!/usr/bin/env python3
"""
Offline ROM/ISO hash lookup helper (RECOMP track).
Matches a SHA-256 (or SHA-1) hash against a USER-SUPPLIED local No-Intro / Redump
XML DAT or JSON file. Streams XML DATs with iterparse to stay memory-safe.
Never ships or downloads copyrighted databases.
"""
from __future__ import annotations

import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


def lookup_json(db_path: Path, target_hash: str) -> dict | None:
    data = json.loads(db_path.read_text(encoding="utf-8"))
    if isinstance(data, dict):
        hit = data.get(target_hash) or data.get(target_hash.lower()) or data.get(target_hash.upper())
        if hit is not None:
            return {"name": hit} if isinstance(hit, str) else hit
    elif isinstance(data, list):
        for entry in data:
            if not isinstance(entry, dict):
                continue
            for key in ("sha256", "sha1"):
                val = str(entry.get(key, "")).upper()
                if val and val == target_hash:
                    return entry
    return None


def lookup_dat(db_path: Path, target_hash: str) -> dict | None:
    for _, elem in ET.iterparse(db_path, events=("end",)):
        if elem.tag == "game":
            name = elem.attrib.get("name", "unknown")
            for rom in elem.findall("rom"):
                for key in ("sha256", "sha1"):
                    val = rom.attrib.get(key, "").upper()
                    if val and val == target_hash:
                        return {
                            "game": name,
                            "rom": rom.attrib.get("name", ""),
                            "matched_by": key,
                        }
            elem.clear()
    return None


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("Usage: python hash-lookup.py <local-dat-or-json> <sha256-or-sha1>", file=sys.stderr)
        return 1

    db_path = Path(argv[1])
    if not db_path.exists():
        print(json.dumps({"status": "DB_NOT_FOUND", "path": str(db_path)}))
        return 1

    target = argv[2].strip().upper()
    if db_path.suffix.lower() == ".json":
        hit = lookup_json(db_path, target)
    else:
        hit = lookup_dat(db_path, target)

    if hit:
        print(json.dumps({"status": "MATCH", "hash": target, "match": hit}, indent=2))
        return 0
    print(json.dumps({"status": "NOT_FOUND", "hash": target}, indent=2))
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
