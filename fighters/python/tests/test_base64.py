from unittest import TestCase

from jobs.base64 import run


class Base64Test(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 100), 0x591991d7)
        self.assertEqual(run(9, 100), 0xf282c169)
        self.assertEqual(run(2026, 100), 0x0cf7e580)
