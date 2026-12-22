# Results

One file per run, written by `make grade`. The site shows those that answered every question of the current exam.

To add a run, open a pull request with:

- `results/MODEL-SEED.json`, as `make grade` wrote it
- `results/answers/MODEL-SEED.jsonl`, the answers, so that anyone can grade them again

`papers/` holds the questions for seeds that have been used, for anyone who wants to sit one without Docker.

Say in the pull request which command you used, and the settings (reasoning effort, tools, number of tries). One try per question; no tools unless you say so. Never edit a result by hand.
