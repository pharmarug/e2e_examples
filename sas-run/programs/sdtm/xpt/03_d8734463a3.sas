proc contents data=sdtm.dm varnum;
run;

proc sql;
  select name, label, type, length
  from dictionary.columns
  where libname = 'SDTM' and memname = 'DM'
  order by varnum;
quit;
