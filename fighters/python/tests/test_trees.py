from unittest import TestCase

from jobs.trees import run


class TreesTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 4, 2), 0x1675ebf7)
        self.assertEqual(run(9, 4, 2), 0x176ad8af)
        self.assertEqual(run(2026, 4, 2), 0xa72148fc)
