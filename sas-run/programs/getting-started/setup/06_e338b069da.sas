/*============================================================
  Program : adsl.sas
  Purpose : Create ADSL (Subject-Level Analysis Dataset)
  Input   : sdtm.dm, sdtm.ex, sdtm.ds
  Output  : adam.adsl (adsl.xpt)
  Author  : Your Name
  Date    : 2024-03-15
  Version : 1.0
============================================================*/

data adsl;
  set sdtm.dm;
  /* Derive treatment variables per SAP Section 3.1 */
  length trt01p trt01a $40 agegr1 $5;
  trt01p = arm;
  trt01a = actarm;

  /* Derive age group per SAP Section 3.2 */
  if . < age < 65 then agegr1 = '<65';
  else if age >= 65 then agegr1 = '>=65';
run;

proc freq data=adsl;
  tables trt01p*agegr1 / nocum nopercent list;
run;
