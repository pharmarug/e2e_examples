proc sort data=adam.adsl out=base; by usubjid; run;
proc sort data=qc.adsl   out=comp; by usubjid; run;

proc compare base=base compare=comp listall
             criterion=1e-8 method=absolute;
  id usubjid;
run;
