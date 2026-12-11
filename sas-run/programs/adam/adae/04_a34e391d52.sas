data adae4;
  set adae3;
  length trtemfl $1;
  if not missing(astdt) and not missing(trtsdt) and
     trtsdt <= astdt <= trtedt + 30 then trtemfl = 'Y';
run;

proc sql;
  select 'Y' as trtemfl, count(*) as n from adae4 where trtemfl = 'Y'
  union all
  select 'NA', count(*) from adae4 where missing(trtemfl);
quit;
