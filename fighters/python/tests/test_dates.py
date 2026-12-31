from unittest import TestCase

from jobs.dates import run


class DatesTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 20), 0xcf77366d)
        self.assertEqual(run(9, 20), 0x10e41e19)
        self.assertEqual(run(2026, 20), 0x02a64521)
