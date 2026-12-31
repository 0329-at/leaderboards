from unittest import TestCase

from jobs.words import run


class WordsTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 100), 0x2cf3dbba)
        self.assertEqual(run(9, 100), 0xb3284208)
        self.assertEqual(run(2026, 100), 0xd96834a6)
