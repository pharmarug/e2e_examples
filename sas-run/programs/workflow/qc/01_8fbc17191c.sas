/* 用 WORK 库模拟 prod / qc 两个版本 (本演示两版一致) */
data prod_adsl;
  set adam.adsl(keep=usubjid age sex trt01a agegr1);
run;

data qc_adsl;
  set adam.adsl(keep=usubjid age sex trt01a agegr1);
run;

proc sort data=prod_adsl out=base; by usubjid; run;
proc sort data=qc_adsl   out=comp; by usubjid; run;

proc compare base=base compare=comp
             listall criterion=1e-10 method=absolute
             out=diff outnoequal outbase outcomp outdif;
  id usubjid;
run;

/* 自动判定: &sysinfo = 0 表示完全一致 */
%put NOTE: PROC COMPARE SYSINFO = &sysinfo;
