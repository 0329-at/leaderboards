from unittest import TestCase

from jobs.squeeze import run


class SqueezeTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 200), 0x49bb9b88)
        self.assertEqual(run(9, 200), 0x5bc7375a)
        self.assertEqual(run(2026, 200), 0x42df79ba)
