from unittest import TestCase

from jobs.regex import run


class RegexTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50), 0x87205c18)
        self.assertEqual(run(9, 50), 0x6b5d1a4e)
        self.assertEqual(run(2026, 50), 0x09eb6b7f)
