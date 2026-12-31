from unittest import TestCase

from jobs.lru import run


class LruTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 10, 200), 0xf352ff62)
        self.assertEqual(run(9, 10, 200), 0x8b90ff8e)
        self.assertEqual(run(2026, 10, 200), 0x72c6d165)
