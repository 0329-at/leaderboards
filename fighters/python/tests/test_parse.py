from unittest import TestCase

from jobs.parse import run


class ParseTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50, 2), 0x918887bd)
        self.assertEqual(run(9, 50, 2), 0x2f8d9551)
        self.assertEqual(run(2026, 50, 2), 0x8cbe556f)
