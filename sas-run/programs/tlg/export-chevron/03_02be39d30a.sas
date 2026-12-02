/* SAS 标准宏通常也要求输入数据满足"宏规范" */
data adsl_std;
  set adam.adsl;
  where saffl = 'Y';
  aage = age;
  if missing(dthfl) then dthfl = 'N';
  if eosstt = 'DISCONTINUED' then dcsreas = 'OTHER';
run;

data adae_std;
  set adam.adae;
  where saffl = 'Y';
  anl01fl = ifc(trtemfl = 'Y', 'Y', 'N');
  if arel in ('POSSIBLE' 'PROBABLE') then arel = 'Y';
  else arel = 'N';
  if missing(aeacn) then aeacn = 'DOSE NOT CHANGED';
run;
