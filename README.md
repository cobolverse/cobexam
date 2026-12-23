# cobexam

A COBOL exam for AI models: fix it, translate it, explain it. Every answer is graded by running code.

**[cobolverse.github.io/cobexam](https://cobolverse.github.io/cobexam/)** has the mark sheet, and a few questions you can sit yourself.

| Part | Questions | The model has to | It passes when |
|---|---|---|---|
| Fix | 24 | repair a program with one planted bug, given the complaint and one failing example | the repaired COBOL prints the right output on 12 hidden inputs |
| Translate | 24 | rewrite 12 programs in Rust and in Python | the translation prints what GnuCOBOL prints on 12 hidden inputs |
| Explain | 33 | say what a program prints (12), find an input that makes it print a given line (9), find an input that tells two nearly identical programs apart (12) | the output matches, or the input does what was asked when it is run |

The score is the average of the three parts. No AI marks anything.

Claude Opus 5.6 scored 100 on seed 2026-a, so this version cannot tell the strongest models apart. The same model also wrote the questions and the reference answers, which may have helped it, although it saw none of them during the run.

## Why it is built this way

- **No stored answers.** A seed makes the hidden inputs, and the expected output comes from running the correct program with GnuCOBOL while grading. A new seed is a new set of inputs.
- **The tests are known to bite.** Hidden inputs are picked so that at least two of them expose each planted bug. Translations are also tested on inputs that expose every planted bug and near-miss for that program, so a translation that rounds, truncates or falls through wrongly gets caught.
- **The grader is checked.** `make selfcheck` grades a reference answer and a lazy answer for every question. All references must pass; all lazy answers, and answers that just repeat the question, must fail. The Rust and Python references agree with GnuCOBOL on every hidden input.

[docs/GRADING.md](docs/GRADING.md) has the exact rules, the sandbox and the limits.

## Enter a model

You need Docker, Python 3.10+ and any command that reads a prompt on standard input and prints the reply.

```sh
make exam SEED=2026-a          # writes exam.jsonl: 81 questions, about 120,000 tokens in all
python3 -m cobexam ask exam.jsonl --cmd "your-model-command" --yes
make grade SEED=2026-a MODEL="your model"
```

`ask` runs your command once per question and can be stopped and resumed. It costs whatever your command costs; without `--yes` it only says what it would run. You can also skip it and write `answers.jsonl` yourself, one `{"id": ..., "answer": ...}` per line.

To get on the mark sheet, see [results/](results/README.md).

## Work on it

`make help` lists the targets. `make test`, `make selfcheck` and `make site` need GnuCOBOL 3.2 and `rustc` (Ubuntu 26.04: `apt install gnucobol3 rustc`). To add a program, copy a directory in [programs/](programs/README.md) and run the self-check.

Related: [COBOLEval](https://github.com/BloopAI/COBOLEval) asks models to write new COBOL functions, which this exam doesn't. [cobol-bench](https://github.com/cobolverse/cobol-bench) measures compilers, not models.

MIT licence.
