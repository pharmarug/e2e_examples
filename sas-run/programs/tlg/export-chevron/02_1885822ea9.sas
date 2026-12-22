/* run_all.sas —— TFL 主控程序 (在本机练习目录建一套迷你项目) */
%let root = &outdir./run_all;
options dlcreatedir;
/* DLDCREATEDIR 每次只建一层目录, 逐层创建 */
libname _mk0 "&root.";
libname _mk1 "&root./logs";
libname _mk2 "&root./output";
libname _mk3 "&root./programs";
libname _mk4 "&root./programs/tlf";
libname _mk0 clear; libname _mk1 clear; libname _mk2 clear;
libname _mk3 clear; libname _mk4 clear;

/* 演示用 TFL 程序 1: 人口学 N 表 */
data _null_;
  file "&root./programs/tlf/t_dm.sas";
  put 'proc sql noprint;';
  put '  create table t_dm as';
  put '  select arm, count(distinct usubjid) as n';
  put '  from adam.adsl where saffl = "Y" group by arm;';
  put 'quit;';
  put 'proc print data=t_dm label noobs;';
  put '  label n = "N";';
  put 'run;';
run;

/* 演示用 TFL 程序 2: AE 概览 */
data _null_;
  file "&root./programs/tlf/t_ae_overview.sas";
  put 'proc sql noprint;';
  put '  create table t_ae as';
  put '  select count(distinct usubjid) as n_subj_teae';
  put '  from adam.adae where saffl = "Y" and trtemfl = "Y";';
  put 'quit;';
  put 'proc print data=t_ae label noobs;';
  put '  label n_subj_teae = "Subjects with any TEAE";';
  put 'run;';
run;

/* 主控: 依次运行, 每个程序独占日志, 汇总运行状态 */
proc sql;
  create table run_log (program char(20), status char(8), seconds num);
quit;

%macro run_tfl(pgm);
  %put NOTE: ===== Running &pgm. =====;
  %let _t0 = %sysfunc(datetime());
  proc printto log="&root./logs/&pgm..log" new; run;
  %include "&root./programs/tlf/&pgm..sas" / source2;
  proc printto; run;
  %let _secs = %sysevalf(%sysfunc(datetime()) - &_t0.);
  %let _secs = %sysfunc(round(&_secs., 0.01));
  %put NOTE: &pgm. finished in &_secs. seconds;
  proc sql;
    insert into run_log values ("&pgm.", "OK", &_secs.);
  quit;
%mend run_tfl;

%run_tfl(t_dm);
%run_tfl(t_ae_overview);

title 'run_all.sas - TFL run log';
proc print data=run_log label noobs;
  label seconds = 'Seconds';
run;
title;

/* 之后 grep 所有 .log 中的 ERROR / WARNING / uninitialized */
