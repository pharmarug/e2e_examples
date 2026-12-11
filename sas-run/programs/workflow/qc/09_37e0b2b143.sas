/* 导出 v5 传输文件供 R / FDA 使用 (与 R 端导出的列一致) */
data work.adsl;
  set adam.adsl(keep=usubjid age sex trt01a saffl);
run;

libname xptout xport "&outdir./adsl.xpt";
proc copy in=work out=xptout memtype=data;
  select adsl;
run;
libname xptout clear;

/* 读回检查 (相当于 R 的 read_xpt() + str()) */
libname rstat xport "&outdir./adsl.xpt";

/* XPORT 引擎不在 CONTENTS 里报观测数, 单独数一下 */
proc sql;
  title "读回检查: 观测数";
  select count(*) as nobs from rstat.adsl;
  title;
quit;

proc contents data=rstat.adsl;
run;
libname rstat clear;
