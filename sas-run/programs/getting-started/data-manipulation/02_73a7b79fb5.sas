data itt;   set sdtm.dm; where arm ne 'Screen Failure'; run;
data arms;  set sdtm.dm; where armcd in ('Pbo' 'Xan_Hi'); run;
data sae;   set sdtm.ae; where aeser = 'Y'; run;

proc sql;
  select 'itt'  as dataset, count(*) as n from itt
  union all
  select 'arms', count(*) from arms
  union all
  select 'sae',  count(*) from sae;
quit;
