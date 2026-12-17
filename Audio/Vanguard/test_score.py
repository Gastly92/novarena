import unittest
from unittest.mock import patch

import score


class OpeningTests(unittest.TestCase):
    def test_short_note_before_zero(self):
        with patch.object(
            score, "THEME", [(0, 65, .1)]
        ):
            queue = sorted(score.events())
        self.assertEqual(queue[0][0], 0)
        # Both synth attacks were early
        # enough to clip the entire note.
        self.assertFalse(any(
            ch in (0, 1)
            for _, _, ch, _, _ in queue
        ))

    def test_partial_note_keeps_end(self):
        with patch.object(
            score, "THEME", [(0, 65, .5)]
        ):
            horn = sorted(
                (t, on)
                for t, on, ch, _, _
                in score.events() if ch == 0
            )
        self.assertEqual(horn[0], (0, 1))
        self.assertGreater(horn[1][0], 0)
        self.assertLess(
            horn[1][0], score.frame(.5)
        )
        self.assertEqual(horn[1][1], 0)


if __name__ == "__main__":
    unittest.main()
