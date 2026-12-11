data dm2;
  set sdtm.dm;
  label AGEGR1 = 'Pooled Age Group 1';
  AGEGR1 = ifc(age < 65, '<65', '>=65');
run;

proc sql;
  select memname, name, label
  from dictionary.columns
  where libname = 'WORK' and memname = 'DM2' and name = 'AGEGR1';
quit;
