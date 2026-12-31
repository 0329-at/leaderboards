from unittest import TestCase

from jobs.bigint import run


class BigintTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 5, 2), 0xb8b10f3d)
        self.assertEqual(run(9, 5, 2), 0x0821646c)
        self.assertEqual(run(2026, 5, 2), 0x9079bbb2)
