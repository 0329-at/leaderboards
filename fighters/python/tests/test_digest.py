from unittest import TestCase

from jobs.digest import run


class DigestTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 100, 3), 0x096af1d8)
        self.assertEqual(run(9, 100, 3), 0x26031f4c)
        self.assertEqual(run(2026, 100, 3), 0xe3742221)
