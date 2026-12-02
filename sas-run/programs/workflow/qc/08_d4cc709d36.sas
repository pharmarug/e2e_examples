/* 读取大 CSV */
proc import datafile="large.csv" out=big dbms=csv replace;
  guessingrows=max;
run;

/* 释放内存 */
proc datasets lib=work kill nolist; quit;

/* 并行: MP CONNECT / SAS Grid */
signon task1 sascmd="!sascmd";
rsubmit task1 wait=no;
  /* ... */
endrsubmit;

/* 计时 */
options fullstimer;
