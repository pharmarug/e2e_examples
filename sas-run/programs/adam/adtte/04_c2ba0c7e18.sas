proc freq data=adam.adtte;
  tables paramcd*cnsr / nocol nopercent;
run;

proc lifetest data=adam.adtte(where=(paramcd = 'TTAE'))
              plots=none;
  time aval * cnsr(1);
  strata trt01a;
run;
