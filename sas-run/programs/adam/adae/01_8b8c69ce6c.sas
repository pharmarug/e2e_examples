proc sort data=sdtm.ae out=ae; by studyid usubjid; run;
proc sort data=adam.adsl(keep=studyid usubjid trtsdt trtedt
                              dthdt eosdt trt01p trt01a saffl
                              age sex race)
          out=adsl_vars;
  by studyid usubjid;
run;

data adae1;
  merge ae(in=a) adsl_vars;
  by studyid usubjid;
  if a;
run;

proc print data=adae1(obs=3) noobs;
  var usubjid aedecod aestdtc trtsdt trt01a;
run;
