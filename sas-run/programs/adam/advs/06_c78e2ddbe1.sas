proc sort data=advs5(where=(not missing(avisitn))) out=anl;
  by usubjid paramcd avisitn atptn adt vsseq;
run;

data anl(keep=usubjid paramcd avisitn atptn vsseq anl01fl);
  set anl;
  by usubjid paramcd avisitn atptn adt vsseq;
  length anl01fl $1;
  if last.atptn then do; anl01fl = 'Y'; output; end;
run;

proc sort data=advs5; by usubjid paramcd avisitn atptn vsseq; run;

data adam.advs;
  merge advs5(in=a) anl;
  by usubjid paramcd avisitn atptn vsseq;
  if a;
run;
