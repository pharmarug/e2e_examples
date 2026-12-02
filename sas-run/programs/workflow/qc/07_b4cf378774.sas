/* SAS: 先建索引, 再 WHERE + CLASS 汇总 */
proc datasets lib=adam nolist;
  modify adlb;
  index create paramcd;
quit;

proc means data=adam.adlb nway noprint;
  where paramcd = 'ALT' and ablfl = 'Y';
  class trt01a;
  var aval;
  output out=alt_bl mean=mean;
run;
