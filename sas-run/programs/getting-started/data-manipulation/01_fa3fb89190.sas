/* SAS 临床数据处理 */
data dm_subset;
  set sdtm.dm;
  where arm ne 'Screen Failure' and age >= 18;
  keep usubjid arm age sex race age_group;
  length age_group $11;
  if age >= 65 then age_group = 'Elderly';
  else age_group = 'Non-Elderly';
run;

proc sort data=dm_subset;
  by arm age;
run;
