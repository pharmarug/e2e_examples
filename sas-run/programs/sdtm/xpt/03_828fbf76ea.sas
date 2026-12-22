proc sql;
  select name, label
  from dictionary.columns
  where libname = 'SDTM' and memname = 'DM'
    and name in ('AGE', 'SEX');
quit;

proc sql;
  create table dm_labels as
  select name, label
  from dictionary.columns
  where libname = 'SDTM' and memname = 'DM'
  order by varnum;
quit;

proc print data=dm_labels(obs=6) noobs;
run;
