from unittest import TestCase

from jobs.nbody import run


class NbodyTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertAlmostEqual(run(1, 10), 0x00347cb1, delta=1)
        self.assertAlmostEqual(run(9, 10), 0x0034cda5, delta=1)
        self.assertAlmostEqual(run(2026, 10), 0x0037d10c, delta=1)
