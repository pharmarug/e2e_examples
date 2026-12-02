ods listing file="&outdir./t_dm.txt";
options ls=133 ps=60 nodate nonumber;
proc report data=final nowd headline;
  /* ... */
run;
ods listing close;
