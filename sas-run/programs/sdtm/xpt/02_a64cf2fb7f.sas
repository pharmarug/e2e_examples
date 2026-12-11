libname xptout xport "%sysfunc(pathname(work))/dm.xpt";

data xptout.dm(label='Demographics');
  set sdtm.dm(keep=studyid usubjid age sex race arm);
run;

libname xptin xport "%sysfunc(pathname(work))/dm.xpt";
/* XPORT 引擎不在 CONTENTS 里报观测数, 单独数一下 (R 端 str 显示 306 obs.) */
proc sql;
  title "读回观测数";
  select count(*) as rows from xptin.dm;
  title;
quit;
proc contents data=xptin.dm varnum;
run;
