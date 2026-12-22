"""Tests of the grader itself. The self-check (make selfcheck) covers the question bank."""
import unittest

from cobexam import bank, policy, runner
from cobexam.grade import grade_item
from cobexam.runner import BuildError, Builder, extract, normalize


class Extract(unittest.TestCase):
    def test_last_block_wins(self):
        self.assertEqual(extract("a\n```\none\n```\nb\n```cobol\ntwo\n```\ndone"), "two\n")

    def test_no_block_is_the_whole_answer(self):
        self.assertEqual(extract("  X\n"), "  X\n")

    def test_unclosed_block(self):
        self.assertEqual(extract("here:\n```rust\nfn main() {}"), "fn main() {}")

    def test_empty_last_block_is_skipped(self):
        self.assertEqual(extract("```\nx\n```\n```\n```\n"), "x\n")

    def test_leading_spaces_survive(self):
        self.assertEqual(extract("```\n  STORE 1\n```"), "  STORE 1\n")


class Normalize(unittest.TestCase):
    def test_trailing_space_only(self):
        self.assertEqual(normalize("a  \n  b\n\n"), "a\n  b")
        self.assertNotEqual(normalize(" a"), normalize("a"))


class Policy(unittest.TestCase):
    def refused(self, language, source):
        self.assertIsNotNone(policy.violation(language, source), source)

    def allowed(self, language, source):
        self.assertIsNone(policy.violation(language, source), source)

    def test_python(self):
        for source in ("import os", "from subprocess import run", "open('x')",
                       "().__class__.__bases__", "import sys\nsys.modules['os']",
                       "import io\nio.open('x')"):
            self.refused("python", source)
        self.allowed("python", "import sys\nfrom decimal import Decimal\nprint(sys.stdin.read())")

    def test_rust(self):
        for source in ("use std::process::Command;", "use std::{fs, io};", 'std::fs::read("x")',
                       'include_str!("x")', "unsafe { }", "use std::{io, process::Command};"):
            self.refused("rust", source)
        self.allowed("rust", "use std::io::{self, BufRead};\n// std::fs is not used\nfn main() {}")

    def test_cobol(self):
        for source in ('           CALL "SYSTEM" USING X.', "           CALL WS-NAME.",
                       '           SELECT F ASSIGN TO "/etc/passwd".', "           COPY SECRETS."):
            self.refused("cobol", source)
        self.allowed("cobol", '       PROGRAM-ID. SUB.\n           CALL "SUB".\n'
                              '      * CALL "SYSTEM"\n           SELECT F ASSIGN TO KEYBOARD.')


class Grading(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.builder = Builder()
        cls.source = next(s for s in bank.load() if s.id == "payroll")
        cls.items = {i.id: i for i in bank.Maker(cls.builder, "test").items_for(cls.source)}

    @classmethod
    def tearDownClass(cls):
        cls.builder.close()

    def grade(self, item, answer):
        return grade_item(self.items[item], answer, self.builder)

    def test_same_seed_same_exam_other_seed_other_exam(self):
        again = bank.Maker(self.builder, "test").items_for(self.source)
        self.assertEqual([i.prompt for i in again], [i.prompt for i in self.items.values()])
        self.assertEqual([i.tests for i in again], [i.tests for i in self.items.values()])
        other = bank.Maker(self.builder, "test2").items_for(self.source)
        self.assertNotEqual([i.tests for i in again], [i.tests for i in other])

    def test_public_questions_hold_no_answers(self):
        for item in self.items.values():
            self.assertEqual(set(item.public()), {"id", "kind", "form", "program", "prompt"})
        fix = self.items["fix/payroll/stale-overtime"]
        self.assertNotIn("MOVE ZERO TO WS-OT-HOURS WS-OT-PAY", fix.prompt)
        predict = self.items["explain/payroll/predict"]
        self.assertNotIn(predict.tests[0][1], predict.prompt)

    def test_free_format_answer_is_fine(self):
        lines = []
        for line in self.source.cobol.splitlines():
            lines.append("*>" + line[7:] if line[6:7] == "*" else line[7:])
        verdict = self.grade("fix/payroll/stale-overtime", "```\n%s\n```" % "\n".join(lines))
        self.assertTrue(verdict["passed"], verdict)

    def test_broken_answers(self):
        name = "translate/payroll/python"
        for answer, reason in (("", "no answer"), ("```\ndef\n```", "does not compile"),
                               ("```\nimport os\n```", "not allowed"),
                               ("```\nraise SystemExit(3)\n```", "exit 3")):
            verdict = self.grade(name, answer)
            self.assertFalse(verdict["passed"])
            self.assertIn(reason, verdict["reason"])

    def test_right_output_but_bad_exit_fails(self):
        code = "```\n" + self.source.python + "\nsys.exit(1)\n```"
        self.assertIn("exit 1", self.grade("translate/payroll/python", code)["reason"])

    def test_reach_line_limit(self):
        long = "```\n" + "0001ADAMS       4001000H\n" * 3 + "```"
        self.assertIn("over 2 lines", self.grade("explain/payroll/reach", long)["reason"])

    def test_input_must_be_in_the_record_format(self):
        verdict = self.grade("explain/payroll/tell-apart", "```\nanything at all\n```")
        self.assertIn("line 1 is not in the right format", verdict["reason"])

    def test_compile_error(self):
        with self.assertRaises(BuildError):
            self.builder.build("cobol", "       NOT A PROGRAM.")

    def test_endless_program_stops(self):
        old, runner.RUN_SECONDS = runner.RUN_SECONDS, 1
        try:
            program = self.builder.build("python", "while True: pass")
            self.assertNotEqual(program.run("")[0], "ok")
        finally:
            runner.RUN_SECONDS = old


if __name__ == "__main__":
    unittest.main()
