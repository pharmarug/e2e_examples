/* 在 AE 中但不在 DM 中的受试者 */
proc sort data=sdtm.ae out=ae; by usubjid; run;
proc sort data=sdtm.dm out=dm(keep=usubjid arm); by usubjid; run;

data orphan_ae  /* 应为 0 条 */
     no_ae;     /* 无 AE 的受试者 */
  merge ae(in=a) dm(in=b);
  by usubjid;
  if a and not b then output orphan_ae;
  if b and not a then output no_ae;
run;

proc sql;
  select 'orphan_ae' as dataset, count(*) as n from orphan_ae
  union all
  select 'no_ae', count(*) from no_ae;
quit;

proc freq data=no_ae;
  tables arm / nocum nopercent;
run;
