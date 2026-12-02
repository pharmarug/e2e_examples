proc means data=sdtm.lb n nmiss;
  var lbstresn;
run;

data lb_nomiss;
  set sdtm.lb;
  where not missing(lbstresn);
run;
