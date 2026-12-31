from unittest import TestCase

from jobs.life import run


class LifeTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 16, 4), 0x63ecb126)
        self.assertEqual(run(9, 16, 4), 0x0d6b5feb)
        self.assertEqual(run(2026, 16, 4), 0xcf00c721)
