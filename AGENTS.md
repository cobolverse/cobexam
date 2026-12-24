# AGENTS.md

cobexam is a COBOL benchmark for AI models. `README.md` says what it is and `docs/GRADING.md` how answers are graded.

| Path | What |
|---|---|
| `programs/` | the question bank (its README explains the files) |
| `honours/` | the systems of the honours paper (its README explains the files) |
| `cobexam/honours.py` | makes the honours questions |
| `cobexam/bank.py` | makes the questions and hidden inputs from a seed |
| `cobexam/grade.py`, `policy.py`, `runner.py` | grade, refuse, compile and run answers |
| `site/` | the GitHub Pages site; `build.py` measures everything it shows |
| `results/` | real runs only |

Rules:

- `make test` and `make selfcheck` must pass. They need GnuCOBOL 3.2 and rustc.
- Never write or edit a result by hand, and never put a score anywhere that did not come from `make grade`.
- Changing a program, a prompt or a grading rule makes old scores incomparable: bump `EXAM` in `cobexam/__init__.py` (ordinary paper) or `cobexam/honours.py` once results exist. The bank hash of both papers covers `bank.py`.
- A new planted bug needs a complaint that describes the symptom, not the cause.
- If you are a model sitting the exam, don't read `programs/` or `honours/`.
