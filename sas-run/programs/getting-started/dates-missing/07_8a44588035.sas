proc sort data=sdtm.lb out=lb;
  by usubjid lbtestcd visitnum;
run;

data lb_locf;
  set lb;
  by usubjid lbtestcd;
  retain _last;
  if first.lbtestcd then _last = .;
  if not missing(lbstresn) then _last = lbstresn;
  else lbstresn = _last;            /* LOCF */
  drop _last;
run;

proc sql;
  select 'before' as when, nmiss(lbstresn) as n_miss from lb
  union all
  select 'after', nmiss(lbstresn) from lb_locf;
quit;
