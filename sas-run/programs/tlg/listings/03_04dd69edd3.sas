options ls=160 ps=50 orientation=landscape;
proc printto print="&outdir./l_ae.txt" new; run;

proc report data=l_ae nowd headline;
  /* ... 同上 ... */
run;

proc printto; run;
