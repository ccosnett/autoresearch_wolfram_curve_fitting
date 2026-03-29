(* ::Package:: *)
(*
  Curve-fitting training script.
  The agent modifies this file to improve val_mse.

  Usage:
      wolframscript -file train.wl
      (* or paste into a notebook in the same directory and evaluate *)
*)

Get @ FileNameJoin[{
  DirectoryName @ Replace[$InputFileName, "" :> NotebookFileName[]],
  "prepare.wl"
}];

(* --------------------------------------------------------------------------- *)
(* Hyperparameters                                                             *)
(* --------------------------------------------------------------------------- *)

learningRate = 0.01;
numIterations = 1000;

(* --------------------------------------------------------------------------- *)
(* Helpers                                                                     *)
(* --------------------------------------------------------------------------- *)

formatNumber[x_, decimals_] := ToString @ NumberForm[
  N @ x,
  {Infinity, decimals},
  NumberPadding -> {"", "0"}
];

(* --------------------------------------------------------------------------- *)
(* Training and evaluation                                                     *)
(* --------------------------------------------------------------------------- *)

data = getData[];
xTrain = data["xTrain"];
yTrain = data["yTrain"];
xVal = data["xVal"];

nSamples = Length @ xTrain;
weight = 0.;
bias = 0.;
completedIterations = 0;

tStart = AbsoluteTime[];

Do[
  If[AbsoluteTime[] - tStart > timeBudget,
    Break[];
  ];

  yPred = weight * xTrain + bias;
  error = yPred - yTrain;

  gradWeight = (2. / nSamples) * Total[xTrain * error];
  gradBias = (2. / nSamples) * Total[error];

  weight -= learningRate * gradWeight;
  bias -= learningRate * gradBias;
  completedIterations = i;

  If[Divisible[i, 100],
    trainMSE = Mean[error^2];
    Print[
      "step ",
      IntegerString[i, 10, 5],
      " | train_mse: ",
      formatNumber[trainMSE, 6]
    ];
  ];
,
  {i, numIterations}
];

trainingTime = AbsoluteTime[] - tStart;
valPredictions = weight * xVal + bias;
valMSE = evaluateMSE[valPredictions];

Print["---"];
Print["val_mse:          ", formatNumber[valMSE, 6]];
Print["training_seconds: ", formatNumber[trainingTime, 1]];
Print["num_iterations:   ", completedIterations];
Print["model:            linear"];
Print["weight:           ", formatNumber[weight, 6]];
Print["bias:             ", formatNumber[bias, 6]];
