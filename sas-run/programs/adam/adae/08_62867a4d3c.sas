proc sort data=adam.adsl(drop=trtsdt trtedt dthdt eosdt trt01p
                              trt01a saffl age sex race)
          out=adsl_rest;
  by studyid usubjid;
run;

data adam.adae;
  merge adae(in=a) adsl_rest;
  by studyid usubjid;
  if a;
run;
