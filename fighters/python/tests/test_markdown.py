from unittest import TestCase

from jobs.markdown import run


class MarkdownTest(TestCase):
    def test_known_answers(self) -> None:
        self.assertEqual(run(1, 40), 0xadd0e289)
        self.assertEqual(run(9, 40), 0xcea4829b)
        self.assertEqual(run(2026, 40), 0x2030048c)
