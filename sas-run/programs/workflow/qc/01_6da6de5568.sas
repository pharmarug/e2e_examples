proc sort data=prod.adsl out=base; by usubjid; run;
proc sort data=qc.adsl   out=comp; by usubjid; run;

proc compare base=base compare=comp
             listall criterion=1e-10 method=absolute
             out=diff outnoequal outbase outcomp outdif;
  id usubjid;
run;

/* 自动判定: &sysinfo = 0 表示完全一致 */
%put NOTE: PROC COMPARE SYSINFO = &sysinfo;
