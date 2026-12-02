data ae_trt;
  merge ae(in=a)
        dm(keep=usubjid arm actarm
           rename=(actarm=trt01a));
  by usubjid;
  if a;
run;
