"""The question bank: programs/ plus a seed makes one exam.

Nothing here is a stored answer key. Hidden inputs come from each program's
generator and the seed, and the right outputs come from running the program
with GnuCOBOL.
"""
import difflib
import hashlib
import importlib.util
import json
import random
import re
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

from . import EXAM
from .runner import normalize

PROGRAMS = Path(__file__).resolve().parent.parent / "programs"
TESTS = 12           # hidden inputs for each fix and translate item
CATCH = 2            # of them, at least this many expose each planted mistake
SEARCH = 400         # candidate inputs to look through for those

HOUSE_RULES = """\
The program is for GnuCOBOL 3.2 (`cobc -x`, default dialect, fixed format, ASCII). It reads \
standard input as a LINE SEQUENTIAL file and writes to standard output. In a signed DISPLAY \
field without SEPARATE, a negative number has the letter p, q, r, s, t, u, v, w, x or y in \
place of its last digit 0 to 9."""

GRADING = "Trailing spaces on a line don't matter; everything else in the output must match exactly."


@dataclass
class Item:
    id: str
    kind: str              # fix, translate, explain
    form: str              # fix, rust, python, predict, reach, tell-apart
    program: str
    prompt: str
    language: str = ""     # what the answer is written in: cobol, rust, python or text
    tests: list = field(default_factory=list)   # (input, expected output)
    key: dict = field(default_factory=dict)     # what else the grader needs
    reference: str = ""    # an answer that must pass (self-check only)
    lazy: str = ""         # an answer that must fail (self-check only)

    def public(self):
        return {"id": self.id, "kind": self.kind, "form": self.form, "program": self.program,
                "prompt": self.prompt}


class Source:
    """One directory of programs/."""

    def __init__(self, path):
        self.id = path.name
        self.cobol = (path / "program.cbl").read_text()
        self.python = (path / "reference.py").read_text()
        self.rust = (path / "reference.rs").read_text()
        self.meta = json.loads((path / "meta.json").read_text())
        spec = importlib.util.spec_from_file_location("gen_" + path.name, path / "gen.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self._gen = module.gen

    def input(self, rng, n, edge):
        lines = self._gen(rng, n, edge)
        for line in lines:
            if not re.fullmatch(self.meta["record"], line):
                raise ValueError("%s: generated a bad record: %r" % (self.id, line))
        return "".join(line + "\n" for line in lines)

    def edited(self, edits):
        text = self.cobol
        for old, new in edits:
            if text.count(old) != 1:
                raise ValueError("%s: edit matches %d times: %r" % (self.id, text.count(old), old))
            text = text.replace(old, new)
        return text


def load():
    return [Source(p) for p in sorted(PROGRAMS.iterdir()) if (p / "program.cbl").exists()]


def digest():
    """Names the exact bank a score came from."""
    total = hashlib.sha256(EXAM.encode())
    files = [f for f in PROGRAMS.rglob("*") if f.is_file() and "__pycache__" not in f.parts]
    for path in sorted(files) + [Path(__file__)]:
        total.update(path.name.encode() + b"\0" + path.read_bytes() + b"\0")
    return total.hexdigest()[:12]


def block(text, language=""):
    return "```%s\n%s\n```" % (language, text.rstrip("\n"))


class Maker:
    def __init__(self, builder, seed):
        self.builder, self.seed = builder, str(seed)

    def rng(self, *name):
        return random.Random("/".join((EXAM, self.seed) + name))

    def output(self, source_text, text):
        status, out = self.builder.build("cobol", source_text).run(text)
        return normalize(out) if status == "ok" else "<%s>" % status

    def right(self, source, text):
        out = self.output(source.cobol, text)
        if out.startswith("<"):
            raise RuntimeError("%s fails on its own input: %s\n%s" % (source.id, out, text))
        return out

    def tests(self, source, rng, wrong):
        """TESTS inputs with their outputs; each program in wrong fails CATCH of them."""
        tests, caught = [], [0] * len(wrong)

        def consider(text, needed):
            right = self.right(source, text)
            hits = [i for i, w in enumerate(wrong) if self.output(w, text) != right]
            if needed and not any(caught[i] < CATCH for i in hits):
                return
            for i in hits:
                caught[i] += 1
            tests.append((text, right))

        for n in (3, 6, 10):
            consider(source.input(rng, n, False), False)
        for _ in range(SEARCH):
            if min(caught, default=CATCH) >= CATCH:
                break
            consider(source.input(rng, rng.randint(3, 14), True), True)
        else:
            raise RuntimeError("%s: no input exposes a planted mistake (%s)" % (source.id, caught))
        while len(tests) < TESTS:
            consider(source.input(rng, rng.randint(3, 14), True), False)
        return tests

    def example(self, source, rng, wrong):
        """The shortest of a few inputs that show the bug, for the ticket."""
        found = []
        for i in range(SEARCH):
            text = source.input(rng, rng.randint(1, 6 + i // 10), True)
            right, got = self.right(source, text), self.output(wrong, text)
            if right != got:
                found.append((len(text), text, right, got))
                if len(found) == 5:
                    break
        return min(found)[1:]

    def fix(self, source, bug):
        name = "fix/%s/%s" % (source.id, bug["id"])
        rng = self.rng(name)
        broken = source.edited(bug["edits"])
        text, right, got = self.example(source, rng, broken)
        prompt = "\n\n".join([
            "This COBOL program has a bug. Find it and fix it.", HOUSE_RULES,
            block(broken, "cobol"), "The bug report says:", "> " + bug["ticket"],
            "For example, for this input:", block(text), "it prints:", block(got),
            "but it should print:", block(right),
            "Your version will be compiled and run on hidden inputs. " + GRADING,
            "Reply with the complete corrected program in one fenced code block."])
        return Item(name, "fix", "fix", source.id, prompt, "cobol",
                    self.tests(source, rng, [broken]), {"broken": broken, "level": bug["level"]},
                    block(source.cobol), block(broken))

    def translate(self, source):
        rng = self.rng("translate/" + source.id)
        mistakes = [source.edited(b["edits"]) for b in source.meta["bugs"]]
        mistakes.append(source.edited(source.meta["twist"]["edits"]))
        tests = self.tests(source, rng, mistakes)
        for language, rules in (
                ("rust", "Rust (2021 edition, standard library only, one file with a `main`)"),
                ("python", "Python 3 (standard library only, one file)")):
            prompt = "\n\n".join([
                "Translate this COBOL program to %s." % rules, HOUSE_RULES,
                block(source.cobol, "cobol"),
                "The translation must read standard input and print exactly what the COBOL program "
                "prints. It will be run on hidden inputs, including edge cases. " + GRADING,
                "It may not start other programs or open files.",
                "Reply with the complete program in one fenced code block."])
            lazy = {"rust": 'fn main() { println!("OK"); }', "python": 'print("OK")'}[language]
            yield Item("translate/%s/%s" % (source.id, language), "translate", language,
                       source.id, prompt, language, tests, {},
                       block(getattr(source, language)), block(lazy))

    def predict(self, source):
        name = "explain/%s/predict" % source.id
        rng = self.rng(name)
        text = source.input(rng, 5, True)
        while not text or len(text.splitlines()) > 12:
            text = source.input(rng, 5, True)
        right = self.right(source, text)
        digits = [m.start() for m in re.finditer(r"\d", right)]
        spot = rng.choice(digits)
        nearly = right[:spot] + str((int(right[spot]) + 1) % 10) + right[spot + 1:]
        prompt = "\n\n".join([
            "What does this COBOL program print?", HOUSE_RULES, block(source.cobol, "cobol"),
            "Its standard input is:", block(text),
            "Work it out without running anything. " + GRADING,
            "Reply with the program's complete output in one fenced code block, the last one in "
            "your answer."])
        return Item(name, "explain", "predict", source.id, prompt, "text", [(text, right)], {},
                    block(right), block(nearly))

    @staticmethod
    def shape(source):
        return ("Every input line must match this regular expression from start to end:\n\n"
                + block(source.meta["record"]))

    def reach(self, source):
        name = "explain/%s/reach" % source.id
        rng, rule = self.rng(name), source.meta["reach"]
        lazy = source.input(rng, 1, False)
        # A line that nothing much, or any ordinary input, prints is no question.
        plain = ["", "\n", lazy] + [source.input(rng, 1 + i % 3, False) for i in range(6)]
        easy = {x for p in plain for x in self.output(source.cobol, p).splitlines()}
        for _ in range(SEARCH):
            text = source.input(rng, rng.randint(1, rule["lines"]), rule["edge"])
            if not 0 < len(text.splitlines()) <= rule["lines"]:
                continue
            lines = [x for x in self.right(source, text).splitlines()
                     if re.search(rule["line"], x) and x not in easy]
            if lines:
                break
        else:
            raise RuntimeError("%s: no reach target" % source.id)
        prompt = "\n\n".join([
            "Find an input that makes this COBOL program print a given line.", HOUSE_RULES,
            block(source.cobol, "cobol"),
            "Give a standard input of at most %d lines for which one line of the output is "
            "exactly this:" % rule["lines"], block(lines[-1]), self.shape(source),
            "Any input that works is right. " + GRADING,
            "Reply with the input in one fenced code block, the last one in your answer."])
        return Item(name, "explain", "reach", source.id, prompt, "text", [],
                    {"record": source.meta["record"], "program": source.cobol, "line": lines[-1], "lines": rule["lines"]},
                    block(text), block(lazy))

    def tell_apart(self, source):
        name = "explain/%s/tell-apart" % source.id
        rng, twist = self.rng(name), source.meta["twist"]
        other = source.edited(twist["edits"])
        diff = "\n".join(list(difflib.unified_diff(
            source.cobol.splitlines(), other.splitlines(), lineterm="", n=2))[2:])
        prompt = "\n\n".join([
            "Find an input that tells two COBOL programs apart.", HOUSE_RULES,
            "This is program A:", block(source.cobol, "cobol"),
            "Program B is the same except for this change:", block(diff, "diff"),
            "On most inputs they print the same thing. Give a standard input of at most 20 lines "
            "for which their outputs differ. " + GRADING, self.shape(source),
            "Reply with the input in one fenced code block, the last one in your answer."])
        return Item(name, "explain", "tell-apart", source.id, prompt, "text", [],
                    {"record": source.meta["record"], "program": source.cobol, "other": other, "lines": 20},
                    block("\n".join(twist["solution"])), block(source.input(rng, 3, False)))

    def items_for(self, source):
        items = [self.fix(source, bug) for bug in source.meta["bugs"]]
        items += self.translate(source)
        items.append(self.predict(source))
        if "reach" in source.meta:
            items.append(self.reach(source))
        items.append(self.tell_apart(source))
        return items


def exam(builder, seed, jobs=4):
    """Every item for one seed, in a fixed order."""
    maker = Maker(builder, seed)
    with ThreadPoolExecutor(jobs) as pool:
        groups = list(pool.map(maker.items_for, load()))
    order = {"fix": 0, "translate": 1, "explain": 2}
    return sorted((i for g in groups for i in g), key=lambda i: (order[i.kind], i.id))
