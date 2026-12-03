"""Independent check of experiment 07 AI claims. Python stdlib only.

Run from any directory: python <repo>/experiments/07-log-analysis/verify.py [--log PATH]
Default input: inputs/access.sample.jsonl (synthetic). Writes nothing; print to stdout.
"""

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import sys

CASE = Path(__file__).resolve().parent
ROOT = CASE.parents[1]
SITE = ROOT / "lab" / "site"

# Claims taken from response.md (AI answer), checked one by one below.
CLAIMS = {
    "total": 8,
    "status_lines": {200: [1, 2, 5, 8], 404: [3, 4, 6, 7]},
    "repeated_404": ("/assets/images/missing-cover.jpg", [3, 4, 6]),
    "single_404": ("/unknown-page.html", [7]),
    "clients": {"127.0.0.1"},
    "methods": {"GET"},
}
SCAN_MARKERS = ("wp-admin", ".env", "../", "%2e%2e", "phpmyadmin", ".git/", "cgi-bin")

results = []


def check(name, expected, actual):
    ok = expected == actual
    results.append(ok)
    print(f'{"PASS" if ok else "FAIL"}: {name} (expected {expected!r}, actual {actual!r})')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--log", type=Path, default=CASE / "inputs" / "access.sample.jsonl")
    args = parser.parse_args()

    rows = []
    for number, line in enumerate(args.log.read_text(encoding="utf-8-sig").splitlines(), 1):
        if line.strip():
            rows.append((number, json.loads(line)))
    print(f"Ievads: {args.log.relative_to(ROOT) if args.log.is_relative_to(ROOT) else args.log}")
    print(f"Rindas: {len(rows)}\n")

    by_status = defaultdict(list)
    for number, row in rows:
        by_status[row["status"]].append(number)
    print("Statusi (neatkarīgs skaits):")
    for status, lines in sorted(by_status.items()):
        print(f"  {status}: {len(lines)} rindas {lines}")
    paths_404 = Counter(row["path"] for _, row in rows if row["status"] == 404)
    print("404 pēc ceļa:")
    for path, count in paths_404.most_common():
        print(f"  {count}x {path}")
    print()

    check("kopējais pieprasījumu skaits", CLAIMS["total"], len(rows))
    for status, lines in CLAIMS["status_lines"].items():
        check(f"statusa {status} rindas", lines, by_status.get(status, []))
    check("citu statusu nav", set(CLAIMS["status_lines"]), set(by_status))
    for label in ("repeated_404", "single_404"):
        path, lines = CLAIMS[label]
        actual = [n for n, r in rows if r["path"] == path and r["status"] == 404]
        check(f"{path} 404 rindas", lines, actual)
    check("klienti", CLAIMS["clients"], {r["client"] for _, r in rows})
    check("metodes", CLAIMS["methods"], {r["method"] for _, r in rows})
    scans = [n for n, r in rows if any(m in r["path"].lower() for m in SCAN_MARKERS)]
    check("skenēšanai raksturīgu ceļu rindas", [], scans)

    # Hypothesis H1: is missing-cover.jpg referenced by site files, and does it exist?
    references = []
    for file in sorted(SITE.rglob("*")):
        if file.suffix in {".html", ".js", ".css", ".json"}:
            for number, text in enumerate(file.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
                if "missing-cover" in text or "unknown-page" in text:
                    references.append(f"{file.relative_to(ROOT)}:{number}")
    exists = (SITE / "assets" / "images" / "missing-cover.jpg").exists()
    print(f"\nH1 pārbaude: missing-cover.jpg eksistē vietnē: {exists}")
    print(f"Atsauces uz missing-cover / unknown-page vietnes failos: {references or 'nav'}")
    check("trūkstošā attēla fails neeksistē", False, exists)

    print(f"\n{sum(results)}/{len(results)} pārbaudes sekmīgas.")
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
