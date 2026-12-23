# How grading works

## Reading the answer

The last fenced code block with something in it is the answer. If there is no fence, the whole reply is.

## Comparing output

Trailing spaces on each line and blank lines at the end are ignored. Everything else must match, and the program must exit with status 0 within 10 seconds.

## The questions

- **Fix.** COBOL is compiled with `cobc -x`, first as fixed format and then as free format. Any program that passes is accepted; it need not be the smallest repair.
- **Translate.** Rust is compiled with `rustc --edition 2021 -O`. Python runs with `python3 -I`.
- **Predict.** The reply is compared with the program's real output.
- **Reach.** Every line of the input must match the record format given in the question. The input is run, and one output line must equal the line asked for. Lines that ordinary inputs print are never asked for.
- **Tell apart.** The same format rule applies. The input is run through both programs, and the outputs must differ. Program A must finish normally.

A question passes or fails as a whole. Results also record how many hidden tests passed.

## The honours questions

- **Fix.** The answer is every changed file, each in its own fenced block labelled with its name; files left out stay as they were. Only the system's own programs and copybooks may be called and copied. The files are compiled together, in fixed format. Every one of the five bugs, left in alone, fails at least two of the hidden inputs, so four out of five is a fail.
- **Translate** and **predict** work as in the ordinary paper.
- **Test deck.** The input must match the record format and the line limit, the correct system must end normally on it, and each of the six changed versions must print something else.

The two papers are scored apart. Results carry the exam version `2026.1` or `2026.1-honours`. Ask every question in a fresh session: the honours questions about one system show parts of each other's answers.

## Hidden inputs

Each fix or translate question has 12 (in the honours paper, at least 12). Three are ordinary. The rest come from the generator's edge mode, which is searched until every planted mistake for that question is exposed by at least two of them. For a fix question that is its own bug. For a translation it is both of the program's bugs and its tell-apart change, or in the honours paper all ten of the system's bugs.

The same seed always makes the same exam. Results carry the exam version and a hash of the question bank; compare scores only when both match.

## The sandbox

Grading runs code that a model wrote. `make grade` does it in a container with no network, a read-only filesystem, no capabilities, an unprivileged user, and limits on memory, processes, time and output. The `grade` command refuses to run outside it unless you pass `--no-sandbox`.

Answers may only read standard input and write standard output. An answer that calls other programs, opens files or imports unusual modules is refused (`cobexam/policy.py`). That stops the shortcut of "translating" a program by running the original. It is a check on honest answers, not a security boundary: the container is the boundary.

## Limits

- The first model to sit it, Claude Opus 5.6, scored 100. The ordinary paper cannot rank models at that level. The honours paper is meant to, but no model has sat it yet. The same model wrote both papers, so its scores may flatter it.
- The programs are public, so a model may have trained on them. A seed changes the inputs, not the programs. `programs/README.md` has a canary string.
- Twelve programs of 70 to 115 lines are a small sample. A difference of one or two questions between models means little; use several seeds.
- The dialect is GnuCOBOL 3.2 with ASCII data.
- Explain questions test whether a model can follow a program. Running code cannot judge how well it writes about one.
