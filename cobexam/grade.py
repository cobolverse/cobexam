"""Grade answers by running them."""
import re
from concurrent.futures import ThreadPoolExecutor

from . import KINDS, bank
from .policy import violation
from .honours import pack
from .runner import BuildError, extract, extract_files, normalize


def _verdict(passed, reason="", **more):
    return dict(passed=passed, reason=reason, **more)


def _program(item, code, builder, language=None):
    if language is None:
        refused = violation(item.language, code)
        if refused:
            return _verdict(False, "not allowed: " + refused)
    try:
        program = builder.build(language or item.language, code)
    except BuildError as error:
        lines = str(error).splitlines()
        first = next((x for x in lines if "error" in x.lower()), lines[0])
        return _verdict(False, "does not compile: " + first[:200])
    right, reason = 0, ""
    for number, (text, expected) in enumerate(item.tests, 1):
        status, out = program.run(text)
        if status == "ok" and normalize(out) == expected:
            right += 1
        elif not reason:
            reason = "test %d: %s" % (number, "wrong output" if status == "ok" else status)
    return _verdict(right == len(item.tests), reason, tests=len(item.tests), tests_passed=right)


def _system(item, answer, builder):
    files = item.key["files"]
    changed = extract_files(answer, files)
    if not changed:
        return _verdict(False, "no file in the answer")
    for text in changed.values():
        refused = violation("cobol", text, files)
        if refused:
            return _verdict(False, "not allowed: " + refused)
    return _program(item, pack(item.key["main"], {**files, **changed}), builder, "system")


def _input(item, code, builder):
    text = code.rstrip("\n") + "\n"
    if not code.strip():
        return _verdict(False, "empty answer")
    if len(text.splitlines()) > item.key["lines"]:
        return _verdict(False, "over %d lines" % item.key["lines"])
    for number, line in enumerate(text.splitlines(), 1):
        if not re.fullmatch(item.key["record"], line):
            return _verdict(False, "line %d is not in the right format" % number)
    language = "system" if item.form == "deck" else "cobol"
    status, out = builder.build(language, item.key["program"]).run(text)
    if status != "ok":
        return _verdict(False, "the program ended with " + status)
    if item.form == "reach":
        found = item.key["line"].rstrip() in normalize(out).splitlines()
        return _verdict(found, "" if found else "the line is not in the output")
    if item.form == "deck":
        runs = [builder.build(language, other).run(text) for other in item.key["others"]]
        same = [str(n) for n, (ended, other) in enumerate(runs, 1)
                if ended == "ok" and normalize(other) == normalize(out)]
        return _verdict(not same, "does not notice change " + ", ".join(same) if same else "")
    status, other = builder.build("cobol", item.key["other"]).run(text)
    differ = status != "ok" or normalize(out) != normalize(other)
    return _verdict(differ, "" if differ else "both programs print the same thing")


def _text(item, code):
    same = normalize(code).strip("\n") == item.tests[0][1].strip("\n")
    return _verdict(same, "" if same else "wrong output")


def grade_item(item, answer, builder):
    """{"passed": bool, "reason": str, ...} for one answer (the model's whole reply)."""
    if answer is None or not answer.strip():
        return _verdict(False, "no answer")
    if item.form == "system":
        return _system(item, answer, builder)
    code = extract(answer)
    if item.form == "predict":
        return _text(item, code)
    if item.form in ("reach", "tell-apart", "deck"):
        return _input(item, code, builder)
    return _program(item, code, builder)


def grade(items, answers, builder, model, seed, jobs=4, paper=bank, **about):
    """The results document. answers maps item id to the model's reply; paper is bank or honours."""
    with ThreadPoolExecutor(jobs) as pool:
        verdicts = list(pool.map(lambda i: grade_item(i, answers.get(i.id), builder), items))
    rows = [dict(id=i.id, kind=i.kind, form=i.form, program=i.program, **v)
            for i, v in zip(items, verdicts)]
    kinds = {}
    for kind in KINDS:
        of_kind = [r["passed"] for r in rows if r["kind"] == kind]
        if of_kind:
            kinds[kind] = {"passed": sum(of_kind), "total": len(of_kind)}
    shares = [k["passed"] / k["total"] for k in kinds.values()]
    score = round(100 * sum(shares) / len(shares), 1) if shares else 0.0
    return dict(exam=paper.EXAM, bank=paper.digest(), seed=str(seed), model=model, **about,
                score=score, kinds=kinds, answered=sum(i.id in answers for i in items),
                items=rows)
