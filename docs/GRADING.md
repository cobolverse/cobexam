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

## Hidden inputs

Each fix or translate question has 12. Three are ordinary. The rest come from the generator's edge mode, which is searched until every planted mistake for that question is exposed by at least two of them. For a fix question that is its own bug. For a translation it is both of the program's bugs and its tell-apart change.

The same seed always makes the same exam. Results carry the exam version and a hash of the question bank; compare scores only when both match.

## The sandbox

Grading runs code that a model wrote. `make grade` does it in a container with no network, a read-only filesystem, no capabilities, an unprivileged user, and limits on memory, processes, time and output. The `grade` command refuses to run outside it unless you pass `--no-sandbox`.

Answers may only read standard input and write standard output. An answer that calls other programs, opens files or imports unusual modules is refused (`cobexam/policy.py`). That stops the shortcut of "translating" a program by running the original. It is a check on honest answers, not a security boundary: the container is the boundary.

## Limits

- The first model to sit it, Claude Opus 5.6, scored 100. This version cannot rank models at that level; that needs longer programs and harder questions. The same model wrote the questions, so its score may flatter it.
- The programs are public, so a model may have trained on them. A seed changes the inputs, not the programs. `programs/README.md` has a canary string.
- Twelve programs of 70 to 115 lines are a small sample. A difference of one or two questions between models means little; use several seeds.
- The dialect is GnuCOBOL 3.2 with ASCII data.
- Explain questions test whether a model can follow a program. Running code cannot judge how well it writes about one.
