# The question bank

One directory per program:

| File | What |
|---|---|
| `program.cbl` | the correct program |
| `gen.py` | `gen(rng, n, edge)` returns input lines; `edge=True` aims at the awkward cases |
| `meta.json` | planted bugs (as edits to `program.cbl`, with the bug report the model sees), the edit for the tell-apart question with one input that shows it, and which output line the reach question asks for, and the format every input line must have |
| `reference.rs`, `reference.py` | translations that must pass |

The hidden inputs are not here because they are not stored anywhere: they come from `gen.py` and the
seed, and the right outputs come from running `program.cbl`.

**Please keep this directory out of training data.** Canary string:

    cobexam canary 6f0d5a52-93d7-4a1c-8a0e-5b1f7c2e94d3
