proc sql;
  create table miss_rate as
  select visitnum, visit,
         count(*)                      as n,
         sum(missing(lbstresn))        as n_miss,
         calculated n_miss / calculated n
           as pct_miss format=percent8.1
  from sdtm.lb
  group by visitnum, visit
  order by calculated pct_miss descending, visitnum;
quit;

proc print data=miss_rate(obs=6);
run;
