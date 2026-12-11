/* 与 R 的 summary() 对齐: Min, Q1, Median, Mean, Q3, Max */
proc means data=sdtm.dm n min q1 median mean q3 max std maxdec=1;
  var age;
run;

proc means data=sdtm.dm n mean std maxdec=1;
  class arm;
  var age;
run;
