data ae_trt;
  merge ae(in=a)
        sdtm.dm(keep=usubjid arm actarm
                rename=(actarm=trt01a));
  by usubjid;
  if a;
run;

proc freq data=ae_trt;
  tables trt01a / nocum nopercent;
run;
