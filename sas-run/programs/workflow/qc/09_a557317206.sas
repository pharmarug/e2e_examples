/* [sas-run] ADAM 库已由运行器定义 */

/* 导出 v5 传输文件供 R / FDA 使用 */
libname xptout xport "/project/study01/data/adam/adsl.xpt";
proc copy in=adam out=xptout memtype=data;
  select adsl;
run;
