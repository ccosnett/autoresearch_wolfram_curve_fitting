# Codex Handoff

This repo is `autoresearch_wolfram_curve_fitting`.

## Purpose

This is a Wolfram Language autoresearch benchmark for **nonlinear 1D curve fitting**.

The intent is to be a better benchmark than the linear-regression repo. In the linear case, the search space is too collapsed: the optimum is basically trivial, so the agent has little room to improve meaningfully. This repo is meant to create a real underfitting vs overfitting tradeoff so the agent can make many meaningful experiments.

The fixed task is:

- learn a noisy nonlinear function from 1D inputs
- optimize for lowest validation MSE
- keep `prepare.wl` fixed
- allow the agent to change only `train.wl`

## Current Design

The current synthetic target in `prepare.wl` is:

- `targetFunction[x_] := Sin[3.0 x] + 0.3 x^2`

The fixed dataset/config currently uses:

- `seed = 42`
- `nTrain = 60`
- `nVal = 200`
- `x` sampled uniformly on `[-3, 3]`
- `noiseStd = 0.15`
- `timeBudget = 10`

This setup was chosen to make a plain linear model underfit, while leaving room for polynomial bases, Fourier features, RBFs, regularization, or a tiny neural net to improve validation MSE.

## File Roles

- `README.md`: human-facing entrypoint and assumptions.
- `program.md`: the real operating manual for the autonomous experiment loop.
- `prepare.wl`: fixed benchmark harness. Do not modify during experiments.
- `train.wl`: mutable training script. This is where experiments happen.
- `.gitignore`: keeps `results.tsv`, `run.log`, `.DS_Store`, and `.idea/` local.
- `.github/workflows/claude.yml`: copied from the sibling repo so GitHub-triggered Claude interactions are available.

## Baseline Model

The current `train.wl` baseline is intentionally weak:

- a 1D linear model `y = weight * x + bias`
- trained with plain gradient descent
- fixed `learningRate = 0.01`
- fixed `numIterations = 1000`
- prints `val_mse:` in a stable format for the experiment loop

This baseline is deliberately not competitive. It exists to establish a floor the agent can improve on.

## Experiment Workflow

The repo follows the same autoresearch pattern as the linear-regression sibling repo:

1. create a fresh branch like `autoresearch/<tag>` from `main`
2. read `README.md`, `prepare.wl`, and `train.wl`
3. initialize local `results.tsv`
4. run the baseline first
5. only edit `train.wl`
6. commit each experiment
7. run `wolframscript -file train.wl > run.log 2>&1`
8. extract the metric with `grep "^val_mse:" run.log`
9. log results to `results.tsv`
10. keep commits only when validation MSE improves

The rules and wording for this are in `program.md`.

## Important Constraints

- `prepare.wl` is the fixed evaluation harness.
- `train.wl` is the only file meant to change during experiments.
- `val_mse` is the ground-truth metric.
- Extra summary lines in `train.wl` output are allowed, but the `val_mse:` line must remain easy to grep.
- `results.tsv` and `run.log` are intentionally local-only.

## What Has Been Done Already

- The repo was created locally and on GitHub.
- Initial scaffold was committed to `main`.
- Files currently tracked are the minimal benchmark files plus the Claude workflow.
- The repo naming is intentional and matches the sibling naming scheme:
  - `autoresearch_wolfram_linear_regression`
  - `autoresearch_wolfram_curve_fitting`

## Verification Status

Structural verification is done:

- file layout exists
- docs are aligned with the intended workflow
- git remote and repo setup are in place

Runtime verification is **not** done yet because `wolframscript` could not run on this machine at scaffold time. The exact error was a local Wolfram activation/license problem, not a code-level syntax check.

That means a fresh agent should treat runtime validation as the first real follow-up step once `wolframscript` is usable.

## Likely Next Steps

1. run `wolframscript -file prepare.wl`
2. run `wolframscript -file train.wl`
3. inspect the baseline `val_mse`
4. decide whether the dataset difficulty is well calibrated

Calibration questions:

- Is the baseline too weak, making improvements too easy?
- Is the baseline too strong, leaving too little headroom?
- Is `noiseStd` too low or too high?
- Are `nTrain` and `nVal` producing a useful overfitting tradeoff?
- Is the target function a good benchmark, or should it be adjusted?

## Design Intent For Future Experiments

The benchmark should reward:

- choosing the right basis family
- choosing model complexity well
- using regularization appropriately
- respecting validation performance rather than training fit
- making improvements that are real, not just more complicated

The benchmark should discourage:

- pointless complexity
- changes that only improve train fit
- breaking the stable output contract used by the experiment loop

## If You Are A Fresh Codex Instance

Start by reading:

- `README.md`
- `program.md`
- `prepare.wl`
- `train.wl`

Then do runtime validation if `wolframscript` is available. If runtime works, the next real job is to check whether the benchmark is tuned well enough to produce interesting experimentation dynamics.
