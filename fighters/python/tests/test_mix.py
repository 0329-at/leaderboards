from unittest import TestCase

from jobs.mix import run


class MixTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50), 0x18d7f22c)
        self.assertEqual(run(9, 50), 0xa3033a3c)
        self.assertEqual(run(2026, 50), 0x8ba33c0d)
