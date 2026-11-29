/* Simulated songs, 100 rows, same variable names as the assignment */
data songs;
  call streaminit(2024);
  do i = 1 to 100;
    loudness = round(rand('normal', -8, 3), 0.1);
    energy = round(rand('uniform'), 0.01);
    lp = -0.5 + 0.45*(loudness + 8) + 2*(energy - 0.5);
    Top10 = (rand('uniform') < 1/(1 + exp(-lp)));
    output;
  end;
run;

data songs_train songs_test;
  set songs;
  if i <= 60 then output songs_train;
  else output songs_test;
run;

/* As written */
title 'As written: p is the probability that Top10 = 0';
proc logistic data=songs_test;
  model Top10 = loudness energy;
  output out=TestPredicted predicted=p;
run;

data TestAccuracy;
  set TestPredicted;
  if p >= 0.5 then PredictedTop10 = 1;
  else PredictedTop10 = 0;
run;

proc freq data=TestAccuracy;
  tables Top10*PredictedTop10 / nocum nopercent;
run;

/* With DESCENDING: p is the probability that Top10 = 1 */
title 'With DESCENDING: p is the probability that Top10 = 1';
proc logistic data=songs_test descending;
  model Top10 = loudness energy;
  output out=TestPredicted2 predicted=p;
run;

data TestAccuracy2;
  set TestPredicted2;
  if p >= 0.5 then PredictedTop10 = 1;
  else PredictedTop10 = 0;
run;

proc freq data=TestAccuracy2;
  tables Top10*PredictedTop10 / nocum nopercent;
run;
