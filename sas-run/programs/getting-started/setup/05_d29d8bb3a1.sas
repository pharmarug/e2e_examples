proc freq data=sdtm.dm;
  tables arm;          /* 单向频数   */
  tables sex*arm;      /* 交叉表     */
run;

proc freq data=sdtm.dm noprint;
  tables arm*sex / out=cnt(drop=percent) list;
run;
