from unittest import TestCase

from jobs.vm import run


class VmTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 50), 0xdda98940)
        self.assertEqual(run(9, 50), 0x7d1037e7)
        self.assertEqual(run(2026, 50), 0x65ab6881)
