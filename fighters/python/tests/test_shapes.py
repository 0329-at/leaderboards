from unittest import TestCase

from jobs.shapes import run


class ShapesTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 2000), 0xe1c9c808)
        self.assertEqual(run(9, 2000), 0xf7de4a34)
        self.assertEqual(run(2026, 2000), 0x76c67dff)
