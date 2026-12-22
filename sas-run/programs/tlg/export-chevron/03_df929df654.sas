/* SAS 标准宏通常也要求输入数据满足"宏规范" */
data adsl_std;
  set adam.adsl(rename=(sex=sex_std));
  where saffl = 'Y';

  /* ADAM 库未附带格式目录, SEX 为原始 M/F;
     转成与 R 端一致的 Male/Female */
  length sex $6;
  if sex_std = 'F' then sex = 'Female';
  else if sex_std = 'M' then sex = 'Male';
  else sex = sex_std;

  aage = age;
  label aage = 'Age (yr)';
  label agegr1 = ' ';  /* 与 R 一致: 行标题用变量名 */
  label sex = ' ';
  label race = ' ';

  if missing(dthfl) then dthfl = 'N';
  if eosstt = 'DISCONTINUED' then dcsreas = 'OTHER';
  else dcsreas = '';
  drop sex_std;
run;

data adae_std;
  set adam.adae;
  where saffl = 'Y';
  anl01fl = ifc(trtemfl = 'Y', 'Y', 'N');
  if arel in ('POSSIBLE' 'PROBABLE') then arel = 'Y';
  else arel = 'N';
  if missing(aeacn) then aeacn = 'DOSE NOT CHANGED';
run;
