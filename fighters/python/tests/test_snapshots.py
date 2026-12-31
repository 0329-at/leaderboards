from unittest import TestCase

from jobs.snapshots import run


class SnapshotsTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50), 0xe171b969)
        self.assertEqual(run(9, 50), 0x099ec980)
        self.assertEqual(run(2026, 50), 0x1c7081bd)
