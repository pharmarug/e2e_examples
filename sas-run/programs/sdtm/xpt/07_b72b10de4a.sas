/* 构造与 R 侧相同的 base / comp（改动 2 个值、删掉 1 个受试者） */
proc sql;
  create table base as
  select usubjid, trt01a, age, sex, saffl
  from adam.adsl;
quit;

data comp;
  set base;
  if usubjid = '01-701-1015' then age = age + 1;
  if usubjid = '01-701-1023' then sex = 'F';
  if usubjid = '01-701-1028' then delete;
run;

proc sort data=base; by usubjid; run;
proc sort data=comp; by usubjid; run;

proc compare base=base compare=comp
             out=diffs outbase outcomp outnoequal noprint;
  id usubjid;
  var trt01a age sex saffl;
run;

proc print data=diffs(obs=6) noobs;
run;

/* 只在一边出现的观测 */
data only_base only_comp;
  merge base(in=a keep=usubjid) comp(in=b keep=usubjid);
  by usubjid;
  if a and not b then output only_base;
  if b and not a then output only_comp;
run;

proc print data=only_base noobs;
run;

proc sql;
  select 'only_base' as dataset, count(*) as n from only_base
  union all select 'only_comp', count(*) from only_comp;
quit;
