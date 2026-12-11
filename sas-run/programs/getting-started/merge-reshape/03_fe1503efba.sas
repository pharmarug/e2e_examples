data weight;
  set sdtm.vs(keep=usubjid visitnum vstestcd vsstresn);
  where vstestcd = 'WEIGHT';
  rename vsstresn = weight;
  drop vstestcd;
run;

proc sort data=weight; by usubjid visitnum; run;
proc sort data=sdtm.lb out=lb; by usubjid visitnum; run;

data lb_wt;
  merge lb(in=a) weight(in=b);
  by usubjid visitnum;
  if a and b;
run;

proc print data=lb_wt(obs=6) noobs;
  var usubjid visitnum lbtestcd lbstresn weight;
run;
