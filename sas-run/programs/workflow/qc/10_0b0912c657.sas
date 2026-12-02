/* R 产出的 XPT 读回 SAS, 再 PROC COMPARE */
libname r_out xport "/project/study01/r_output/adsl.xpt";
proc compare base=adam.adsl compare=r_out.adsl
             criterion=1e-8 listall;
  id usubjid;
run;
