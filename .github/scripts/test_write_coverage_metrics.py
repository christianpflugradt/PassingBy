import json
import tempfile
import unittest
from pathlib import Path
from typing import cast

import write_coverage_metrics


def export(covered: int, count: int) -> str:
    return json.dumps({"data": [{"totals": {"lines": {"covered": covered, "count": count}}}]})


class WriteCoverageMetricsTest(unittest.TestCase):
    def write(self, content: str) -> dict[str, object]:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            _ = (root / "export.json").write_text(content, encoding="utf-8")
            write_coverage_metrics.write_metrics(root / "export.json", root / "out")
            return cast("dict[str, object]", json.loads((root / "out" / "coverage.json").read_text(encoding="utf-8")))

    def test_writes_line_coverage_as_badge_metric(self) -> None:
        self.assertEqual(
            self.write(export(1263, 1332)),
            {"id": "coverage", "label": "coverage", "value": 94.82, "kind": "percent", "badge": True},
        )

    def test_value_is_null_without_measured_lines(self) -> None:
        self.assertIsNone(self.write(export(0, 0))["value"])

    def test_rejects_an_export_without_totals(self) -> None:
        with self.assertRaises(KeyError):
            _ = self.write(json.dumps({"data": [{}]}))


if __name__ == "__main__":
    _ = unittest.main()
