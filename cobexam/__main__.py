"""python3 -m cobexam: write the exam, sit it, grade it, check the grader."""
import argparse
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from pathlib import Path

from . import bank, honours
from .grade import grade, grade_item
from .runner import Builder

PAPERS = {"ordinary": bank, "honours": honours}


def read_jsonl(path):
    if not Path(path).exists():
        return []
    return [json.loads(x) for x in Path(path).read_text(encoding="utf-8").splitlines() if x.strip()]


def write(path, text):
    """path - is standard output, so that the container needs no writable mount."""
    if path == "-":
        sys.stdout.write(text)
    else:
        Path(path).write_text(text)


def pick(items, only):
    return [i for i in items if not only or any(i.id.startswith(o) for o in only)]


def cmd_build(args):
    with Builder() as builder:
        items = pick(args.paper.exam(builder, args.seed, args.jobs), args.only)
    write(args.out, "".join(json.dumps(i.public()) + "\n" for i in items))
    size = sum(len(i.prompt) for i in items)
    print("%s: %d questions, about %d thousand tokens of prompts (exam %s, seed %s)" % (
        args.out, len(items), round(size / 3.2 / 1000), args.paper.EXAM, args.seed), file=sys.stderr)


def cmd_ask(args):
    """Run --cmd once per question: prompt on stdin, answer on stdout. Resumes."""
    questions = read_jsonl(args.exam)
    done = {a["id"] for a in read_jsonl(args.out)}
    todo = [q for q in questions if q["id"] not in done]
    print("%d questions, %d already answered. Each of the other %d runs: %s" % (
        len(questions), len(questions) - len(todo), len(todo), args.cmd))
    if todo and not args.yes:
        print("This may cost money. Add --yes to start.")
        return 1
    failed = 0

    def ask(question):
        try:
            return question, subprocess.run(args.cmd, shell=True, input=question["prompt"],
                                            encoding="utf-8", errors="replace",
                                            stdout=subprocess.PIPE, timeout=args.timeout)
        except subprocess.TimeoutExpired:
            return question, None

    with ThreadPoolExecutor(args.jobs) as pool, open(args.out, "a", encoding="utf-8") as out:
        for question, run in pool.map(ask, todo):
            if run is None or run.returncode:
                failed += 1
                print("  %s: %s" % (question["id"], "timed out" if run is None
                                    else "exit %d" % run.returncode), file=sys.stderr)
                continue
            out.write(json.dumps({"id": question["id"], "answer": run.stdout}) + "\n")
            out.flush()
    if failed:
        print("%d failed and were not recorded; run the same command to retry them" % failed)
    return 1 if failed else 0


def show(result):
    print("%s: %.1f  (exam %s, seed %s, bank %s)" % (
        result["model"], result["score"], result["exam"], result["seed"], result["bank"]),
        file=sys.stderr)
    for kind, k in result["kinds"].items():
        print("  %-10s %3d of %3d" % (kind, k["passed"], k["total"]), file=sys.stderr)


def cmd_grade(args):
    if not os.environ.get("COBEXAM_SANDBOX") and not args.no_sandbox:
        print("Grading runs code a model wrote. Do it in the container (make grade), or pass "
              "--no-sandbox if this machine is disposable.", file=sys.stderr)
        return 2
    answers = {a["id"]: a["answer"] for a in read_jsonl(args.answers)}
    if not answers:
        print("no answers in %s" % args.answers, file=sys.stderr)
        return 2
    with Builder() as builder:
        items = args.paper.exam(builder, args.seed, args.jobs)
        unknown = set(answers) - {i.id for i in items}
        if unknown:
            print("not in this exam: %s" % ", ".join(sorted(unknown)), file=sys.stderr)
            return 2
        result = grade(items, answers, builder, args.model, args.seed, args.jobs,
                       paper=args.paper, date=args.date, settings=args.settings)
    show(result)
    if args.out:
        write(args.out, json.dumps(result, indent=1) + "\n")
    return 0


def cmd_selfcheck(args):
    """Every reference answer passes and every lazy answer fails, for each seed."""
    bad = 0
    with Builder() as builder:
        for seed in args.seeds:
            items = pick(args.paper.exam(builder, seed, args.jobs), args.only)
            with ThreadPoolExecutor(args.jobs) as pool:
                pairs = list(pool.map(lambda i: (grade_item(i, i.reference, builder),
                                                 grade_item(i, i.lazy, builder),
                                                 grade_item(i, i.prompt, builder),
                                                 [grade_item(i, n, builder)
                                                  for n in i.key.get("near", [])]), items))
            for item, (good, lazy, parrot, near) in zip(items, pairs):
                for bug, verdict in zip(item.key.get("bugs", []), near):
                    if verdict["passed"]:
                        bad += 1
                        print("seed %s %s: passes with %s left in" % (seed, item.id, bug))
                if not good["passed"]:
                    bad += 1
                    print("seed %s %s: the reference answer fails: %s" % (
                        seed, item.id, good["reason"]))
                if lazy["passed"]:
                    bad += 1
                    print("seed %s %s: the lazy answer passes" % (seed, item.id))
                if parrot["passed"]:
                    bad += 1
                    print("seed %s %s: repeating the question passes" % (seed, item.id))
            print("seed %s: %d questions, %d references pass, %d lazy answers fail" % (
                seed, len(items), sum(g["passed"] for g, _, _, _ in pairs),
                sum(not z["passed"] for _, z, _, _ in pairs)))
    print("self-check " + ("FAILED: %d problems" % bad if bad else "passed"))
    return 1 if bad else 0


def main():
    parser = argparse.ArgumentParser(prog="cobexam", description=__doc__)
    parser.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    sub = parser.add_subparsers(dest="command", required=True)

    p = sub.add_parser("build", help="write the questions for a seed (no answers in them)")
    p.add_argument("--seed", required=True)
    p.add_argument("--out", default="exam.jsonl")
    p.add_argument("--only", action="append", help="ids starting with this, e.g. fix/ (repeatable)")
    p.set_defaults(run=cmd_build)

    p = sub.add_parser("ask", help="put the questions to a model through any command")
    p.add_argument("exam")
    p.add_argument("--cmd", required=True, help="reads the prompt on stdin, prints the answer")
    p.add_argument("--out", default="answers.jsonl")
    p.add_argument("--timeout", type=int, default=900)
    p.add_argument("--yes", action="store_true", help="start; without it, only say what would run")
    p.set_defaults(run=cmd_ask)

    p = sub.add_parser("grade", help="run the answers and score them")
    p.add_argument("answers", help='lines of {"id": ..., "answer": ...}')
    p.add_argument("--seed", required=True)
    p.add_argument("--model", required=True)
    p.add_argument("--settings", default="", help="anything that affects the score, for the record")
    p.add_argument("--date", default=date.today().isoformat())
    p.add_argument("--out", help="write the results JSON here")
    p.add_argument("--no-sandbox", action="store_true")
    p.set_defaults(run=cmd_grade)

    p = sub.add_parser("selfcheck", help="prove the grader on known good and bad answers")
    p.add_argument("--seeds", nargs="+", default=["practice", "check-1", "check-2"])
    p.add_argument("--only", action="append")
    p.set_defaults(run=cmd_selfcheck)

    for name in ("build", "grade", "selfcheck"):
        sub.choices[name].add_argument("--paper", choices=PAPERS, default="ordinary")

    args = parser.parse_args()
    if "paper" in args:
        args.paper = PAPERS[args.paper]
    sys.exit(args.run(args) or 0)


if __name__ == "__main__":
    main()
