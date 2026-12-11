ods graphics / width=7in height=4in;

data adtr;
  set adam.adtr;
  where paramcd = 'SDIAM';
run;

proc sql;
  create table best as
  select usubjid, arm, min(pchg) as best_pchg
  from adtr
  where avisitn > 0 and not missing(pchg)
  group by usubjid, arm
  order by best_pchg desc;
quit;

data best;
  set best;
  ord = _n_;
run;

title 'Best Percentage Change from Baseline in Target Lesions';
proc sgplot data=best;
  vbarparm category=ord response=best_pchg / group=arm;
  refline -30 20 / axis=y lineattrs=(pattern=dash color=red);
  xaxis display=(novalues noticks) label='Subject';
  yaxis label='Best % Change from Baseline';
run;
title;
