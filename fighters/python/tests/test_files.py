from unittest import TestCase

from jobs.files import run


class FilesTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 20), 0x8540c784)
        self.assertEqual(run(9, 20), 0x49280aa7)
        self.assertEqual(run(2026, 20), 0xf8275eee)
