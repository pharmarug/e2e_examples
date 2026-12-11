proc sql;
  create table dup_dm as
  select usubjid, count(*) as n
  from sdtm.dm
  group by usubjid
  having count(*) > 1;
quit;
/* 或者：proc sort nodupkey dupout=dup_dm; by usubjid; */

proc print data=dup_dm(obs=6) noobs;
run;

proc sql;
  select count(*) as n_dup from dup_dm;
quit;
