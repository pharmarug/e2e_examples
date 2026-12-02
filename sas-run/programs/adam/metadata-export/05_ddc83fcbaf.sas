/* 1) ATTRIB 设置长度 / 标签 / 格式（见上一节 CALL EXECUTE） */
/* 2) 数据集标签 */
proc datasets lib=adam nolist;
  modify adsl(label='Subject-Level Analysis Dataset');
quit;

/* 3) 导出 V5 XPT */
libname xptout xport "/project/submission/adam/adsl.xpt";

proc copy in=adam out=xptout memtype=data;
  select adsl;
run;

libname xptout clear;

/* 或者使用 SAS 提供的宏（支持 V5/V8） */
%loc2xpt(libref=adam, memlist=adsl,
         filespec='/project/submission/adam/adsl.xpt',
         format=V5);
