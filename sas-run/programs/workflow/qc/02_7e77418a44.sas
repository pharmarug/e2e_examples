/* QC 程序员独立推导 (故意把 >= 65 写成 > 65) */
data qc_adsl;
  set adam.adsl(keep=usubjid age sex trt01a);
  length agegr1 $5;
  if age > 65 then agegr1 = '>64';      /* bug: 应为 >= 65 */
  else if not missing(age) then agegr1 = '18-64';
run;

proc compare base=adam.adsl(keep=usubjid age sex trt01a agegr1)
             compare=qc_adsl listall out=diff outnoequal;
  id usubjid;
run;

proc print data=diff; run;
