from unittest import TestCase

from jobs.matrix import run


class MatrixTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 8), 0x1937b450)
        self.assertEqual(run(9, 8), 0x3716b440)
        self.assertEqual(run(2026, 8), 0x26c7cb53)
