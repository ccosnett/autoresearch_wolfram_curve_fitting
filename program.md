# autoresearch (Wolfram Language, curve fitting)

This is an experiment to have the LLM do its own research.

## Setup

To set up a new experiment, work with the user to:

1. **Agree on a run tag**: propose a tag based on today's date (e.g. `mar5`). The branch `autoresearch/<tag>` must not already exist — this is a fresh run.
2. **Create the branch**: `git checkout -b autoresearch/<tag>` from current `main`.
3. **Read the in-scope files**: The repo is small. Read these files for full context:
   - `README.md` — repository context.
   - `prepare.wl` — fixed constants, data generation, and evaluation. Do not modify.
   - `train.wl` — the file you modify. Training algorithm, hyperparameters, basis functions, regularization, feature engineering.
4. **Initialize results.tsv**: Create `results.tsv` with just the header row. The baseline will be recorded after the first run. This file stays local and is ignored by git.
5. **Confirm and go**: Confirm setup looks good.

Once you get confirmation, kick off the experimentation.

## Experimentation

Each experiment runs locally. The training script runs for a **fixed time budget** (defined in `prepare.wl`). You launch it simply as: `wolframscript -file train.wl`.

**What you CAN do:**
- Modify `train.wl` — this is the only file you edit. Everything is fair game: polynomial features, Fourier features, radial basis functions, regularization, closed-form solutions, feature normalization, tiny neural nets, different optimizers, hyperparameters, etc.

**What you CANNOT do:**
- Modify `prepare.wl`. It is read-only. It contains the fixed evaluation, data generation, and training constants.
- Install new packages or add dependencies. You can only use built-in Wolfram Language functions.
- Modify the evaluation harness. The `evaluateMSE` function in `prepare.wl` is the ground truth metric.

**The goal is simple: get the lowest val_mse.** Since the time budget is fixed, you don't need to worry much about training time. The real challenge is model selection: the task has a real underfitting/overfitting tradeoff, so more complexity does not automatically help.

**Simplicity criterion**: All else being equal, simpler is better. A tiny improvement that adds ugly complexity is not worth it. Conversely, if you can delete code and get equal or better results, that is a win.

**The first run**: Your very first run should always be to establish the baseline, so you will run the training script as is.

## Output format

Once the script finishes it prints a summary that includes at least:

```
---
val_mse:          1.234567
training_seconds: 0.0
num_iterations:   1000
```

Additional summary lines are allowed and may change as the model changes. The only line the experiment loop relies on is:

```
val_mse:          ...
```

You can extract the key metric from the log file:

```
grep "^val_mse:" run.log
```

## Logging results

When an experiment is done, log it to `results.tsv` (tab-separated, NOT comma-separated — commas break in descriptions).

The TSV has a header row and 4 columns:

```
commit	val_mse	status	description
```

1. git commit hash (short, 7 chars)
2. val_mse achieved (e.g. 1.234567) — use 0.000000 for crashes
3. status: `keep`, `discard`, or `crash`
4. short text description of what this experiment tried

Example:

```
commit	val_mse	status	description
a1b2c3d	1.234567	keep	baseline linear model
b2c3d4e	0.654321	keep	degree 5 polynomial basis with ridge penalty
c3d4e5f	0.900000	discard	degree 15 polynomial basis without regularization
d4e5f6g	0.000000	crash	broken feature construction
```

## The experiment loop

The experiment runs on a dedicated branch (e.g. `autoresearch/mar5`).

LOOP FOREVER:

1. Look at the git state: the current branch/commit we're on
2. Tune `train.wl` with an experimental idea by directly hacking the code.
3. git commit
4. Run the experiment: `wolframscript -file train.wl > run.log 2>&1` (redirect everything — do NOT use tee or let output flood your context). This log file stays local and is ignored by git.
5. Read out the results: `grep "^val_mse:" run.log`
6. If the grep output is empty, the run crashed. Run `tail -n 50 run.log` to read the error and attempt a fix. If you can't get things to work after more than a few attempts, give up.
7. Record the results in the tsv (NOTE: do not commit the `results.tsv` file; it stays untracked by git)
8. If val_mse improved (lower), you "advance" the branch, keeping the git commit
9. If val_mse is equal or worse, you git reset back to where you started

The idea is that you are a completely autonomous researcher trying things out. If they work, keep. If they don't, discard. If you feel like you're getting stuck, re-read the in-scope files and look for a simpler or better-biased model family.

**Timeout**: Each experiment should finish in seconds for this problem. If a run exceeds the time budget by more than 2x, kill it and treat it as a failure (discard and revert).

**Crashes**: If a run crashes, use your judgment. If it's something dumb and easy to fix, fix it and re-run. If the idea itself is fundamentally broken, log `crash`, skip it, and move on.

**NEVER STOP**: Once the experiment loop has begun (after the initial setup), do NOT pause to ask the human if you should continue. The loop runs until the human interrupts you.
