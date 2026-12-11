proc freq data=sdtm.dm;
  tables arm / nocum nopercent;                  /* 单向频数 */
  tables sex*arm / nocum nopercent norow nocol;  /* 交叉表   */
run;

proc freq data=sdtm.dm noprint;
  tables arm*sex / out=cnt(drop=percent) list;
run;

proc print data=cnt;
run;
