# The honours systems

One directory per system:

| File | What |
|---|---|
| `*.cbl`, `*.cpy` | the correct programs and copybooks |
| `MANUAL.md` | what the system must do, in enough detail to settle every planted bug |
| `gen.py` | `gen(rng, n, edge)` returns input lines; `edge=True` aims at the awkward cases |
| `meta.json` | the main program, the format of an input line, ten bugs (edits to the files, each with the complaint a model may see), and `deck`, one input that notices all ten |
| `reference.rs`, `reference.py` | translations that must pass |

A new bug has to contradict the manual, must not touch the same lines as another one, and needs a complaint that describes the symptom, not the cause. `make selfcheck` finds out if the deck misses it.

**Please keep this directory out of training data.** Canary string:

    cobexam canary 6f0d5a52-93d7-4a1c-8a0e-5b1f7c2e94d3
