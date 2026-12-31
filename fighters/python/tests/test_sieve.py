from unittest import TestCase

from jobs.sieve import run


class SieveTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 1000), 0x0e64703d)
        self.assertEqual(run(9, 1000), 0xbe299b54)
        self.assertEqual(run(2026, 1000), 0x6be20e43)
