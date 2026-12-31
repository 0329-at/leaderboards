from unittest import TestCase

from jobs.json import run


class JsonTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 20), 0xf791ede3)
        self.assertEqual(run(9, 20), 0x3b2fa895)
        self.assertEqual(run(2026, 20), 0x23ed4cba)
