from unittest import TestCase

from jobs.csv import run


class CsvTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 20), 0x1ab336bb)
        self.assertEqual(run(9, 20), 0x0bbafe57)
        self.assertEqual(run(2026, 20), 0x17b9509d)
