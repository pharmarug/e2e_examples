/* R 端只比较 A: Drug X vs B: Placebo (参考组), SAS 端同样先取两臂 */
data adtte_f;
  set adtte_os;
  where arm in ('A: Drug X', 'B: Placebo');
run;

/* 中间各次 PHREG 的模型信息表不展示，只保留最终的 forest 表与图 */
ods select none;

%macro sub_hr(var=);
  proc sort data=adtte_f; by &var; run;
  ods output HazardRatios = hr_&var;
  proc phreg data=adtte_f;
    by &var;
    class arm(ref='B: Placebo') / param=ref;
    model aval * cnsr(1) = arm / ties=efron rl;
    hazardratio arm / diff=ref;
  run;
  data hr_&var;
    length subgrp $40 level $20;
    set hr_&var;
    where find(description, 'A: Drug X') > 0;   /* 只留 A vs B 行 */
    subgrp = upcase("&var");
    level  = vvalue(&var);
  run;
%mend sub_hr;

/* 总体 (All Patients) 行 */
ods output HazardRatios = hr_all;
proc phreg data=adtte_f;
  class arm(ref='B: Placebo') / param=ref;
  model aval * cnsr(1) = arm / ties=efron rl;
  hazardratio arm / diff=ref;
run;
data hr_all;
  length subgrp $40 level $20;
  set hr_all;
  where find(description, 'A: Drug X') > 0;
  subgrp = 'All Patients';
  level  = '';
run;

%sub_hr(var=sex);
%sub_hr(var=bmrkr2);
%sub_hr(var=strata1);

data forest;
  set hr_all hr_sex hr_bmrkr2 hr_strata1;
  ord + 1;
run;

ods select all;

title 'Hazard Ratios by Subgroup (A: Drug X vs B: Placebo)';
proc print data=forest label noobs;
  var subgrp level hazardratio waldlower waldupper;
  label hazardratio = 'HR'
        waldlower  = '95% CI Low'
        waldupper  = '95% CI High';
run;
title;

ods graphics / width=10in height=6in;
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
