from unittest import TestCase

from jobs.sort import run


class SortTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 100), 0x4469fb69)
        self.assertEqual(run(9, 100), 0xf1ab87d8)
        self.assertEqual(run(2026, 100), 0xd0eca2f6)
