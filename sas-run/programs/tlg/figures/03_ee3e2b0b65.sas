%macro sub_hr(var=);
  proc sort data=adtte_os; by &var; run;
  ods output HazardRatios = hr_&var;
  proc phreg data=adtte_os;
    by &var;
    class arm(ref='B: Placebo') / param=ref;
    model aval * cnsr(1) = arm / ties=efron rl;
    hazardratio arm / diff=ref;
  run;
  data hr_&var;
    length subgrp $40 level $20;
    set hr_&var;
    subgrp = "&var";
    level  = vvalue(&var);
  run;
%mend sub_hr;
%sub_hr(var=sex);
%sub_hr(var=bmrkr2);
%sub_hr(var=strata1);

data forest;
  set hr_all hr_sex hr_bmrkr2 hr_strata1;
  ord + 1;
run;

proc sgplot data=forest noautolegend;
  highlow y=ord low=waldlower high=waldupper;
  scatter y=ord x=hazardratio
          / markerattrs=(symbol=squarefilled);
  refline 1 / axis=x;
  yaxistable subgrp level / position=left;
  yaxistable hazardratio waldlower waldupper
          / position=right;
  xaxis type=log logbase=10 label='Hazard Ratio';
  yaxis reverse display=none;
run;
