data base;
  set sdtm.lb(keep=usubjid lbtestcd lbstresn lbblfl);
  where lbblfl = 'Y';
  rename lbstresn = base;
  drop lbblfl;
run;

proc sort data=base nodupkey; by usubjid lbtestcd; run;
proc sort data=sdtm.lb out=lb; by usubjid lbtestcd; run;

data lb_bocf;
  merge lb(in=a) base;
  by usubjid lbtestcd;
  if a;
  if missing(lbstresn) then lbstresn = base;   /* BOCF */
run;

proc print data=lb_bocf(obs=6) noobs;
  var usubjid lbtestcd visitnum lbblfl base lbstresn;
run;
