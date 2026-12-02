proc sql;
  create table trtdt as
  select usubjid,
         min(exstdt) as trtsdt format=date9.
                     label='Date of First Exposure to Treatment',
         max(exendt) as trtedt format=date9.
                     label='Date of Last Exposure to Treatment'
  from ex_ext
  group by usubjid;
quit;

proc sort data=adsl_trt; by usubjid; run;

data adsl_dt;
  merge adsl_trt(in=a) trtdt;
  by usubjid;
  if a;
  if nmiss(trtsdt, trtedt) = 0 then trtdurd = trtedt - trtsdt + 1;
run;
