proc sql;
  title "SEX values not in codelist";
  select distinct a.sex
  from adsl as a
  where a.sex not in (select code from spec_cl
                      where codelist = 'SEX');
quit;
