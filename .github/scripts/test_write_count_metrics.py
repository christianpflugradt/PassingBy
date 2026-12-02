import json
import tempfile
import unittest
from pathlib import Path
from typing import cast

import write_count_metrics

SCC = [{"Name": "Swift", "Code": 1200}, {"Name": "Shell", "Code": 34}]
OUTPUT = "Running domain: 3 tests\nPassingByTests: 38 tests passed (all suites)\n"


class WriteCountMetricsTest(unittest.TestCase):
    def test_writes_lines_of_code_and_test_count_as_badge_metrics(self) -> None:
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            _ = (root / "scc.json").write_text(json.dumps(SCC), encoding="utf-8")
            _ = (root / "tests.txt").write_text(OUTPUT, encoding="utf-8")
            write_count_metrics.write_metrics(root / "scc.json", root / "tests.txt", root / "out")
            loc = cast("object", json.loads((root / "out" / "loc.json").read_text(encoding="utf-8")))
            tests = cast("object", json.loads((root / "out" / "tests.json").read_text(encoding="utf-8")))
        self.assertEqual(loc, {"id": "loc", "label": "LOC", "value": 1234, "kind": "loc", "badge": True})
        self.assertEqual(tests, {"id": "tests", "label": "tests", "value": 38, "kind": "tests", "badge": True})

    def test_rejects_output_without_all_suites_summary(self) -> None:
        for output in ("", "PassingByTests: 5 tests passed (domain)\n"):
            with self.assertRaises(ValueError):
                _ = write_count_metrics.test_count(output)


if __name__ == "__main__":
    _ = unittest.main()
