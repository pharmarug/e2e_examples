proc sort data=adam.adsl(where=(arm ne 'Screen Failure'))
          out=ref_adsl;
  by usubjid;
run;

proc sql;
  select 'ours' as dataset, count(*) as n from adsl
  union all select 'reference', count(*) from ref_adsl
  order by dataset;
quit;

proc compare base=ref_adsl compare=adsl
             criterion=0;
  id usubjid;
  var trtsdt trtedt trtdurd saffl dthdt lstalvdt;
run;
