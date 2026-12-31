from unittest import TestCase

from jobs.route import run


class RouteTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50), 0x0121baa8)
        self.assertEqual(run(9, 50), 0x40d3c8e8)
        self.assertEqual(run(2026, 50), 0x5f766293)
