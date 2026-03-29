(* ::Package:: *)
(*
  Data preparation and evaluation for the nonlinear curve-fitting toy problem.

  Generates synthetic data from a fixed nonlinear function with noise.
  Fixed random seed ensures reproducibility across experiments.

  DO NOT MODIFY THIS FILE - it is the fixed evaluation harness.

  Usage:
      wolframscript -file prepare.wl
      (* also loaded by train.wl via Get["prepare.wl"] *)
*)

(* --------------------------------------------------------------------------- *)
(* Constants (fixed, do not modify)                                            *)
(* --------------------------------------------------------------------------- *)

seed = 42;
nTrain = 60;
nVal = 200;
timeBudget = 10; (* seconds - generous for this problem *)
xMin = -3.0;
xMax = 3.0;
noiseStd = 0.15;

targetFunction[x_] := Sin[3.0 x] + 0.3 x^2;

(* --------------------------------------------------------------------------- *)
(* Data generation (deterministic)                                             *)
(* --------------------------------------------------------------------------- *)

generateData[] := Module[{xAll, yAll},
  BlockRandom[
    SeedRandom[seed];
    xAll = RandomReal[{xMin, xMax}, nTrain + nVal];
    yAll = targetFunction /@ xAll + RandomVariate[NormalDistribution[0, noiseStd], nTrain + nVal];
  ];
  <|
    "xTrain" -> xAll[[;; nTrain]],
    "yTrain" -> yAll[[;; nTrain]],
    "xVal" -> xAll[[nTrain + 1 ;;]],
    "yVal" -> yAll[[nTrain + 1 ;;]]
  |>
];

(* Cache so repeated loads don't regenerate *)
getData[] := getData[] = generateData[];

(* --------------------------------------------------------------------------- *)
(* Evaluation (DO NOT CHANGE - this is the fixed metric)                       *)
(* --------------------------------------------------------------------------- *)

evaluateMSE[predictions_] := evaluateMSE[predictions, getData[]["yVal"]];

evaluateMSE[predictions_, yTrue_] := Module[{preds, targets},
  preds = Flatten[predictions];
  targets = Flatten[yTrue];
  If[Length[preds] =!= Length[targets],
    Print["Shape mismatch: predictions length ", Length[preds],
          " vs targets length ", Length[targets]];
    Abort[];
  ];
  N[Mean[(preds - targets)^2]]
];

(* --------------------------------------------------------------------------- *)
(* Main - run to verify data generation                                        *)
(* --------------------------------------------------------------------------- *)

If[
  Length[$ScriptCommandLine] > 0 && StringContainsQ[First[$ScriptCommandLine], "prepare"],
  Module[{data, yTrain, baselineMSE, fmt},
    data = getData[];
    yTrain = data["yTrain"];
    baselineMSE = evaluateMSE[ConstantArray[Mean[yTrain], nVal]];
    fmt[x_] := ToString[NumberForm[x, 6]];

    Print["Nonlinear curve-fitting toy problem"];
    Print["  Train size:  ", nTrain];
    Print["  Val size:    ", nVal];
    Print["  x range:     [", xMin, ", ", xMax, "]"];
    Print["  Noise std:   ", noiseStd];
    Print["  Time budget: ", timeBudget, "s"];
    Print[];
    Print["  xTrain range: [", fmt[Min[data["xTrain"]]], ", ", fmt[Max[data["xTrain"]]], "]"];
    Print["  yTrain range: [", fmt[Min[yTrain]], ", ", fmt[Max[yTrain]], "]"];
    Print["  xVal range:   [", fmt[Min[data["xVal"]]], ", ", fmt[Max[data["xVal"]]], "]"];
    Print["  yVal range:   [", fmt[Min[data["yVal"]]], ", ", fmt[Max[data["yVal"]]], "]"];
    Print[];
    Print["  Baseline MSE (predict mean): ", fmt[baselineMSE]];
    Print[];
    Print["Ready to train. Run: wolframscript -file train.wl"];
  ];
];
