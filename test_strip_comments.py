import unittest

from strip_comments import strip_comments


class StripCommentsTests(unittest.TestCase):
    def test_strips_comments_without_touching_strings(self):
        source = (
            '10 PRINT "REM: comment": REM discard\n'
            '20 REM discard entire line\n'
            '30 A$=": REM":PRINT A$: REM discard\n'
        )
        self.assertEqual(
            strip_comments(source),
            '10 PRINT "REM: comment"\n30 A$=": REM":PRINT A$\n',
        )

    def test_preserves_jump_targets_and_duplicate_executable_line(self):
        source = (
            "10 GOSUB 100:IF A=1 THEN 200: GOTO 300\n"
            "100 REM subroutine\n"
            "110 RETURN\n"
            "200 REM target\n"
            "300 REM duplicate comment\n"
            "300 END\n"
            "400 REM unused\n"
        )
        self.assertEqual(
            strip_comments(source),
            "10 GOSUB 100:IF A=1 THEN 200: GOTO 300\n"
            "100 REM\n110 RETURN\n200 REM\n300 END\n",
        )

    def test_rejects_unnumbered_input(self):
        with self.assertRaises(ValueError):
            strip_comments("not BASIC\n")


if __name__ == "__main__":
    unittest.main()
