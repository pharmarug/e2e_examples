/* SAS: 先建索引, 再 WHERE + CLASS 汇总
   (adam 库是只读的, 先复制到 WORK 再建索引) */
data work.adlb;
  set adam.adlb;
run;

proc datasets lib=work nolist;
  modify adlb;
  index create paramcd;
quit;

proc means data=work.adlb nway noprint;
  where paramcd = 'ALT' and ablfl = 'Y';
  class trt01a;
  var aval;
  output out=alt_bl n=n mean=mean;
run;
