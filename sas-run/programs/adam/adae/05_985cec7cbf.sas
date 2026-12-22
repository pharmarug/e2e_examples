data adae4;
  set adae3;
  length trtemfl $1;
  if not missing(trtsdt) then do;
    /* 开始日期缺失：结束日期缺失或在治疗开始后 -> TEAE */
    if missing(astdt) and (missing(aendt) or aendt >= trtsdt)
      then trtemfl = 'Y';
    else if trtsdt <= astdt <= trtedt + 30
      then trtemfl = 'Y';
  end;
run;

proc sql;
  select 'Y' as trtemfl, count(*) as n from adae4 where trtemfl = 'Y'
  union all
  select 'NA', count(*) from adae4 where missing(trtemfl);
quit;
