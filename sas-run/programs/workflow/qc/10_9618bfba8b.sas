/* "R 产出"的 XPT 读回 SAS, 再 PROC COMPARE
   (此处用上一步导出的同名 XPT 演示; 实际中读 R 端写出的文件) */
libname r_out xport "&outdir./adsl.xpt";
proc compare base=adam.adsl(keep=usubjid age sex trt01a saffl)
             compare=r_out.adsl
             criterion=1e-8 listall;
  id usubjid;
run;
libname r_out clear;
