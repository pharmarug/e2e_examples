/* run_adam.sas —— ADaM 主控程序 */
%let root = /project/study01;
options mprint mlogic symbolgen nofmterr;
/* [sas-run] SDTM 库已由运行器定义 */
/* [sas-run] ADAM 库已由运行器定义 */

%macro run(pgm);
  %put NOTE: ===== Running &pgm =====;
  proc printto log="&root/logs/&pgm..log" new; run;
  %include "&root/programs/adam/&pgm..sas";
  proc printto; run;
  %if &syserr > 4 %then %put ERROR: &pgm failed (syserr=&syserr);
%mend run;

%run(adsl);   /* 先 ADSL */
%run(adae);   /* 再 ADAE */
%run(advs);   /* 再 ADVS */
%run(adlb);   /* 再 ADLB */
%run(adtte);  /* 最后 ADTTE */

/* 每个程序结尾导出 XPT：%loc2xpt(...) */
%put NOTE: === All ADaM datasets created ===;
