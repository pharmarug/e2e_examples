proc means data=sdtm.lb n nmiss mean;
  var lbstresn;
run;

data lb_nomiss;
  set sdtm.lb;
  where not missing(lbstresn);
run;

proc sql;
  select count(*) as nobs from lb_nomiss;
quit;
