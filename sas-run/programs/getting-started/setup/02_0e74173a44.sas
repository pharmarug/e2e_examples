proc contents data=sdtm.dm varnum;
run;

/* 只要行列数 */
proc sql;
  select count(*) as nobs from sdtm.dm;
quit;
