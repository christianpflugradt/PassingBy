"""Write the line coverage of the llvm-cov export as a metric for the Statistics workflow."""

import json
import sys
from pathlib import Path
from typing import TypedDict, cast

EXPECTED_ARGC = 3


class Lines(TypedDict):
    covered: int
    count: int


class Totals(TypedDict):
    lines: Lines


class CoverageData(TypedDict):
    totals: Totals


class CoverageExport(TypedDict):
    data: list[CoverageData]


def line_coverage(export: CoverageExport) -> float | None:
    totals = export["data"][0]["totals"]["lines"]
    return round(totals["covered"] * 100 / totals["count"], 2) if totals["count"] else None


def write_metrics(export_path: Path, output_dir: Path) -> None:
    export = cast("CoverageExport", json.loads(export_path.read_text(encoding="utf-8")))
    output_dir.mkdir(parents=True, exist_ok=True)
    metric = {"id": "coverage", "label": "coverage", "value": line_coverage(export), "kind": "percent", "badge": True}
    _ = (output_dir / "coverage.json").write_text(json.dumps(metric, indent=2) + "\n", encoding="utf-8")


def main(argv: list[str]) -> int:
    if len(argv) != EXPECTED_ARGC:
        print("Usage: write_coverage_metrics.py <llvm-cov-export.json> <output-dir>", file=sys.stderr)
        return 2
    write_metrics(Path(argv[1]), Path(argv[2]))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv))
    except Exception as error:  # A crash is a technical failure, never a FAIL verdict.
        print(f"ERROR: {type(error).__name__}: {error}", file=sys.stderr)
        sys.exit(2)
