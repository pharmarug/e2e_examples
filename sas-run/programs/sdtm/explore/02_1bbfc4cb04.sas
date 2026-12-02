proc sql;
  create table dup_dm as
  select usubjid, count(*) as n
  from sdtm.dm
  group by usubjid
  having count(*) > 1;
quit;
/* 或者：proc sort nodupkey dupout=dup_dm; by usubjid; */
