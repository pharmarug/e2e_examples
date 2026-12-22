/* SAS: 先建索引, 再 WHERE + CLASS 汇总
   (adam 库是只读的, 先复制到 WORK 再建索引) */
data work.adlb;
  set adam.adlb;
run;

proc datasets lib=work nolist;
  modify adlb;
  index create paramcd;
quit;

/* R 端先打印 nrow(adlb), 这里对应输出总行数 */
proc sql;
  title "adlb 行数 (nrow(adlb))";
  select count(*) as rows from work.adlb;
  title;
quit;

proc means data=work.adlb nway noprint;
  where paramcd = 'ALT' and ablfl = 'Y';
  class trt01a;
  var aval;
  output out=alt_bl n=n mean=mean;
run;

/* 只列 R 端展示的三列, 均值保留 5 位小数与其对齐 */
proc print data=alt_bl noobs;
  var trt01a n mean;
  format mean 12.5;
run;
