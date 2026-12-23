"""Build the site: sit the practice exam with known answers, and collect real results.

Everything on the page is measured here or read from results/*.json, which
`make grade` writes. Nothing on the mark sheet is typed in.
"""
import argparse
import difflib
import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT))

from cobexam import EXAM, bank, honours  # noqa: E402
from cobexam.grade import grade  # noqa: E402
from cobexam.runner import Builder  # noqa: E402

SEED = "practice"


def bug_lines(broken, fixed):
    """Lines of the broken program that a finger could fairly point at."""
    a, b = broken.splitlines(), fixed.splitlines()
    lines, patch = set(), []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        # Something missing: the line before the gap and the line after it.
        lines.update(range(i1 + 1, i2 + 1) if i2 > i1 else (i1, i1 + 1))
        patch += [("- ", x) for x in a[i1:i2]] + [("+ ", x) for x in b[j1:j2]]
    indent = min(len(x) - len(x.lstrip()) for _, x in patch)
    return sorted(lines), "\n".join(sign + x[indent:] for sign, x in patch)


def row(result, note="", example=False):
    return {"model": result["model"], "score": result["score"], "kinds": result["kinds"],
            "seed": result["seed"], "date": result.get("date", ""), "note": note,
            "settings": result.get("settings", ""), "example": example}


def sit(builder, paper, jobs):
    """The practice exam, a perfect paper and a lazy one. Stops if either gets the wrong mark."""
    items = paper.exam(builder, SEED, jobs)
    top = grade(items, {i.id: i.reference for i in items}, builder, "The reference answers",
                SEED, jobs, paper)
    lazy = grade(items, {i.id: i.lazy for i in items}, builder, "The lazy answers", SEED, jobs, paper)
    if (top["score"], lazy["score"]) != (100.0, 0.0):
        sys.exit("the grader is off: references %s, lazy %s" % (top["score"], lazy["score"]))
    return items, top, lazy


def real_results(paper, questions):
    """Rows for the runs in results/ that sat this version of the paper, whole."""
    rows = []
    for path in sorted((ROOT / "results").glob("*.json")):
        result = json.loads(path.read_text())
        if result["exam"] == paper.EXAM and result["answered"] == questions:
            rows.append(row(result))
        else:
            print("not on the %s sheet: %s" % (paper.EXAM, path.name))
    return sorted(rows, key=lambda r: -r["score"])


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="_site")
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    out = Path(args.out)
    sources = {s.id: s for s in bank.load()}
    with Builder() as builder:
        items, top, lazy = sit(builder, bank, args.jobs)
        hard, hard_top, hard_lazy = sit(builder, honours, args.jobs)
    real = real_results(bank, len(items))

    questions = []
    for item in items:
        source = sources[item.program]
        base = {"id": item.id, "program": item.program, "title": source.meta["title"]}
        if item.form == "predict":
            text, right = item.tests[0]
            questions.append(dict(base, form="predict", code=source.cobol, input=text, answer=right))
        elif item.form == "fix":
            bug = next(b for b in source.meta["bugs"] if item.id.endswith("/" + b["id"]))
            lines, patch = bug_lines(item.key["broken"], source.cobol)
            questions.append(dict(base, form="bug", code=item.key["broken"], ticket=bug["ticket"],
                                  level=bug["level"], lines=lines, patch=patch))

    forms = {}
    for item in items:
        forms[item.form] = forms.get(item.form, 0) + 1
    data = {
        "exam": EXAM, "bank": bank.digest(), "seed": SEED, "total": len(items),
        "tests": sum(len(i.tests) for i in items if i.kind != "explain"),
        "kinds": {k: v["total"] for k, v in top["kinds"].items()}, "forms": forms,
        "rows": real,
        "checks": [row(top, "a perfect paper, so the exam can be passed", True),
                   row(lazy, "the program handed back unrepaired, output off by one digit", True)],
        "programs": [{"id": s.id, "title": s.meta["title"], "features": s.meta["features"],
                      "lines": len(s.cobol.splitlines())} for s in sources.values()],
        "questions": questions,
        "honours": {
            "exam": honours.EXAM, "bank": honours.digest(), "total": len(hard),
            "tests": sum(len(i.tests) for i in hard if i.kind != "explain"),
            "kinds": {k: v["total"] for k, v in hard_top["kinds"].items()},
            "rows": real_results(honours, len(hard)),
            "checks": [row(hard_top, "a perfect paper", True),
                       row(hard_lazy, "nothing repaired, output off by one digit", True)],
            "systems": [{"id": s.id, "title": s.meta["title"], "features": s.meta["features"],
                         "files": len(s.files),
                         "lines": sum(len(t.splitlines()) for t in s.files.values())}
                        for s in honours.load()]}}

    out.mkdir(parents=True, exist_ok=True)
    for name in ("index.html", "style.css", "app.js"):
        shutil.copy(HERE / name, out / name)
    shutil.copytree(HERE / "fonts", out / "fonts", dirs_exist_ok=True)
    (out / "data.json").write_text(json.dumps(data))
    print("%s: %d questions, %d real results" % (out, len(items), len(real)))


if __name__ == "__main__":
    main()
