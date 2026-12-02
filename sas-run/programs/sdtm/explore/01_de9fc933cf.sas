proc sql;
  select memname, nobs, nvar
  from dictionary.tables
  where libname = 'SDTM'
    and memname in ('DM' 'AE' 'EX' 'LB' 'VS' 'DS' 'MH' 'CM')
  order by memname;
quit;
