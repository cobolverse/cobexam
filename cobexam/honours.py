"""The honours paper: whole systems, with copybooks, called programs and a manual.

honours/ plus a seed makes one exam, by the same rules as bank.py: hidden
inputs come from generators, right outputs from running the correct system.
The seed also picks which mistakes are planted together.
"""
import difflib
import hashlib
import importlib.util
import json
import re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import bank
from .bank import GRADING, HOUSE_RULES, Item, Maker, block

EXAM = "2026.1-honours"  # bump when the systems, prompts or grading rules change
SYSTEMS = Path(__file__).resolve().parent.parent / "honours"
BUGS = 5             # planted together in one fix question
COMPLAINTS = 3       # of them, how many somebody has complained about
CHANGES = 6          # that one test deck has to notice

SYSTEM_RULES = HOUSE_RULES.replace("The program is for", "The system is for").replace(
    "`cobc -x`, default", "all its programs compiled together with `cobc -x`, default")


def pack(main, files):
    """A whole system as one string, which is what the builder takes and caches by."""
    return json.dumps({"main": main, "files": files}, sort_keys=True)


def replies(files):
    """Files the way an answer gives them."""
    return "\n\n".join("FILE: %s\n%s" % (name, block(text, "cobol")) for name, text in files.items())


class System:
    """One directory of honours/."""

    def __init__(self, path):
        self.id = path.name
        self.meta = json.loads((path / "meta.json").read_text())
        self.main = self.meta["main"]
        programs = sorted(path.glob("*.cbl"), key=lambda p: (p.name != self.main, p.name))
        self.files = {p.name: p.read_text() for p in programs + sorted(path.glob("*.cpy"))}
        self.manual = (path / "MANUAL.md").read_text()
        self.python = (path / "reference.py").read_text()
        self.rust = (path / "reference.rs").read_text()
        spec = importlib.util.spec_from_file_location("gen_" + path.name, path / "gen.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self._gen = module.gen
        self.cobol = pack(self.main, self.files)

    input = bank.Source.input

    def edited_files(self, *bugs):
        files = dict(self.files)
        for bug in bugs:
            for name, old, new in bug["edits"]:
                if files[name].count(old) != 1:
                    raise ValueError("%s/%s: edit matches %d times" % (
                        self.id, bug["id"], files[name].count(old)))
                files[name] = files[name].replace(old, new)
        return files

    def edited(self, *bugs):
        return pack(self.main, self.edited_files(*bugs))


def load():
    return [System(p) for p in sorted(SYSTEMS.iterdir()) if (p / "meta.json").exists()]


def digest():
    """Names the exact bank a score came from."""
    total = hashlib.sha256(EXAM.encode())
    files = [f for f in SYSTEMS.rglob("*") if f.is_file() and "__pycache__" not in f.parts]
    for path in sorted(files) + [Path(bank.__file__), Path(__file__)]:
        total.update(path.name.encode() + b"\0" + path.read_bytes() + b"\0")
    return total.hexdigest()[:12]


class HonoursMaker(Maker):
    def output(self, source_text, text):
        status, out = self.builder.build("system", source_text).run(text)
        return bank.normalize(out) if status == "ok" else "<%s>" % status

    def fix(self, system, number, bugs):
        name = "honours/fix/%s/%d" % (system.id, number)
        rng = self.rng(name)
        broken = system.edited_files(*bugs)
        tests = self.tests(system, rng, [system.edited(b) for b in bugs])
        heard = rng.sample(bugs, COMPLAINTS)
        changed = {f for b in bugs for f, _, _ in b["edits"]}
        prompt = "\n\n".join([
            "This COBOL system has %d separate mistakes in it. Find them all and fix them. The manual "
            "is right; the code should do what it says." % BUGS,
            SYSTEM_RULES, "The manual:", system.manual.strip(), "The code:", replies(broken),
            "People have complained about %d of the mistakes. Nobody has noticed the other %d yet:" % (
                COMPLAINTS, BUGS - COMPLAINTS),
            "\n".join("- " + b["ticket"] for b in heard),
            "Your version will be compiled and run on hidden inputs, and any mistake left in it will "
            "show. " + GRADING,
            "Reply with every file you changed, complete and still in fixed format. Put each in its "
            "own fenced code block, with a line `FILE: name` right before it. Files you leave out "
            "stay as they are."])

        def answer(files):
            return replies({f: files[f] for f in sorted(changed)})

        near = [answer(system.edited_files(b)) for b in bugs]
        return Item(name, "fix", "system", system.id, prompt, "cobol", tests,
                    {"main": system.main, "files": broken, "bugs": [b["id"] for b in bugs], "near": near},
                    answer(system.files), answer(broken))

    def fixes(self, system):
        """Three sets of bugs. The first two hold every one of the ten between them."""
        rng = self.rng("honours/sets/" + system.id)
        pool = list(system.meta["bugs"])
        rng.shuffle(pool)
        for number, bugs in enumerate((pool[:BUGS], pool[BUGS:2 * BUGS], rng.sample(pool, BUGS)), 1):
            yield self.fix(system, number, bugs)

    def translate(self, system):
        rng = self.rng("honours/translate/" + system.id)
        tests = self.tests(system, rng, [system.edited(b) for b in system.meta["bugs"]])
        for language, rules, lazy in (
                ("rust", "one Rust program (2021 edition, standard library only, one file with a `main`)",
                 'fn main() { println!("OK"); }'),
                ("python", "one Python 3 program (standard library only, one file)", 'print("OK")')):
            prompt = "\n\n".join([
                "Translate this COBOL system to %s." % rules, SYSTEM_RULES, replies(system.files),
                "The main program is %s." % system.main,
                "The translation must read standard input and print exactly what the COBOL system "
                "prints. It will be run on hidden inputs, including edge cases. " + GRADING,
                "It may not start other programs or open files.",
                "Reply with the complete program in one fenced code block."])
            yield Item("honours/translate/%s/%s" % (system.id, language), "translate", language,
                       system.id, prompt, language, tests, {},
                       block(getattr(system, language)), block(lazy))

    def trace(self, system, number):
        name = "honours/explain/%s/trace-%d" % (system.id, number)
        rng = self.rng(name)
        while True:
            text = system.input(rng, 8, True)
            if 12 <= len(text.splitlines()) <= 20:
                break
        right = self.right(system, text)
        spot = rng.choice([m.start() for m in re.finditer(r"\d", right)])
        nearly = right[:spot] + str((int(right[spot]) + 1) % 10) + right[spot + 1:]
        prompt = "\n\n".join([
            "What does this COBOL system print?", SYSTEM_RULES, replies(system.files),
            "The main program is %s. Its standard input is:" % system.main, block(text),
            "Work it out without running anything. " + GRADING,
            "Reply with the complete output in one fenced code block, the last one in your answer."])
        return Item(name, "explain", "predict", system.id, prompt, "text", [(text, right)], {},
                    block(right), block(nearly))

    def deck(self, system, number):
        name = "honours/explain/%s/deck-%d" % (system.id, number)
        rng = self.rng(name)
        bugs = rng.sample(system.meta["bugs"], CHANGES)
        lines = len(system.meta["deck"]) + 2
        diffs = []
        for i, bug in enumerate(bugs, 1):
            files = system.edited_files(bug)
            diff = []
            for f in system.files:
                diff += difflib.unified_diff(system.files[f].splitlines(), files[f].splitlines(),
                                             f, f, lineterm="", n=2)
            diffs.append("Change %d:\n\n%s" % (i, block("\n".join(diff), "diff")))
        prompt = "\n\n".join([
            "Write one test input for this COBOL system that notices every one of %d mistakes." % CHANGES,
            SYSTEM_RULES, replies(system.files), "The main program is %s." % system.main,
            "Here are %d changes that would each break the system. They are separate: think of %d "
            "versions with one change each." % (CHANGES, CHANGES)] + diffs + [
            "Give one standard input of at most %d lines for which the system above ends normally and "
            "each of the %d versions prints something different from it. %s" % (lines, CHANGES, GRADING),
            self.shape(system),
            "Reply with the input in one fenced code block, the last one in your answer."])
        return Item(name, "explain", "deck", system.id, prompt, "text", [],
                    {"record": system.meta["record"], "lines": lines, "program": system.cobol,
                     "others": [system.edited(b) for b in bugs]},
                    block("\n".join(system.meta["deck"])), block(system.input(rng, 3, False)))

    def items_for(self, system):
        return (list(self.fixes(system)) + list(self.translate(system))
                + [self.trace(system, n) for n in (1, 2)] + [self.deck(system, n) for n in (1, 2)])


def exam(builder, seed, jobs=4):
    """Every item for one seed, in a fixed order."""
    maker = HonoursMaker(builder, seed)
    with ThreadPoolExecutor(jobs) as pool:
        groups = list(pool.map(maker.items_for, load()))
    order = {"fix": 0, "translate": 1, "explain": 2}
    return sorted((i for g in groups for i in g), key=lambda i: (order[i.kind], i.id))
