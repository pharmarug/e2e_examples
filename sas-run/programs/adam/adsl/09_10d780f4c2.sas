proc sort data=adam_ref.adsl(where=(arm ne 'Screen Failure'))
          out=ref_adsl;
  by usubjid;
run;

proc compare base=ref_adsl compare=adsl
             listall criterion=0;
  id usubjid;
  var trtsdt trtedt trtdurd saffl dthdt lstalvdt;
run;
