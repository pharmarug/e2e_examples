/* run_all.sas —— TFL 主控程序 */
%let root = /project/study01;
/* [sas-run] ADAM 库已由运行器定义 */
%let outdir = &root./output;

%macro run_tfl(pgm);
  %put NOTE: ===== Running &pgm. =====;
  %let _t0 = %sysfunc(datetime());
  proc printto log="&root./logs/&pgm..log" new; run;
  %include "&root./programs/tlf/&pgm..sas" / source2;
  proc printto; run;
  %put NOTE: &pgm. finished in
       %sysevalf(%sysfunc(datetime()) - &_t0.) seconds;
%mend run_tfl;

%run_tfl(t_dm);          /* T14.1.1 Demographics   */
%run_tfl(t_ae_overview); /* T14.3.1 AE Overview    */
%run_tfl(t_ae_soc_pt);   /* T14.3.2 AE by SOC/PT   */
%run_tfl(t_vs_chg);      /* T14.2.1 VS Change      */
%run_tfl(f_km_os);       /* F14.2.1 KM Plot        */
%run_tfl(l_ae);          /* L16.2.7 AE Listing     */

/* 之后 grep 所有 .log 中的 ERROR / WARNING / uninitialized */
