/* SAS7BDAT：LIBNAME 指向目录 */
/* [sas-run] SDTM 库已由运行器定义 */

data dm; set sdtm.dm; run;
data ae; set sdtm.ae; run;

/* XPT：XPORT 引擎 */
libname xptin xport "data/sdtm/dm.xpt";
proc copy in=xptin out=work;
run;
