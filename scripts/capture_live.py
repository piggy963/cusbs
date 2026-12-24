#!/usr/bin/env python3
"""Read-only capture of CUSBS into archives; never writes to the original site."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import HTTPError
from datetime import datetime, timezone
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
BASE = "https://cusbs.soc.srcf.net/"
LOCAL = ROOT / "archives/snapshots/local"
LIVE = ROOT / "archives/snapshots/live"

def fetch(rel):
    row = {"path": rel, "url": BASE + rel}
    try:
        with urlopen(Request(row["url"], headers={"User-Agent": "CUSBS content preservation/1.0"}), timeout=25) as response:
            data = response.read()
            target = LIVE / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
            row.update(status=response.status, final_url=response.url, bytes=len(data), sha256=hashlib.sha256(data).hexdigest())
            row["matches_local"] = hashlib.sha256((LOCAL / rel).read_bytes()).hexdigest() == row["sha256"]
    except HTTPError as error:
        row.update(status=error.code, error=str(error))
    except Exception as error:
        row.update(status="unverified", error=str(error))
    return row

if __name__ == "__main__":
    paths = [str(p.relative_to(LOCAL)) for p in sorted(LOCAL.rglob("*")) if p.is_file()]
    with ThreadPoolExecutor(max_workers=8) as pool:
        rows = list(pool.map(fetch, paths))
    report = {"captured_at": datetime.now(timezone.utc).isoformat(), "base_url": BASE, "files": rows}
    (ROOT / "docs/live-capture.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"captured": sum(r.get("status") == 200 for r in rows), "total": len(rows), "differences": [r["path"] for r in rows if r.get("matches_local") is False], "unavailable": [r["path"] for r in rows if r.get("status") != 200]}, indent=2))
