data adtte;
  set adtte_os adtte_ttae;
  if nmiss(adt, startdt) = 0 then aval = adt - startdt + 1;
  length avalu $8;
  avalu = 'DAYS';
run;

proc sort data=adtte; by studyid usubjid paramcd; run;

data adam.adtte;
  merge adtte(in=a)
        adam.adsl(keep=studyid usubjid trt01p trt01a age sex
                       race saffl);
  by studyid usubjid;
  if a;
run;
