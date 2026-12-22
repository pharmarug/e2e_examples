/* 准备一张迷你 demographics 汇总表 (对应 R 的 tbl_dm) */
proc sql;
  create table t_dm as
  select arm as trt, count(distinct usubjid) as n
  from adam.adsl
  where saffl = 'Y'
  group by arm;
quit;

options orientation=landscape nodate nonumber papersize=letter ps=60;

/* 导出过程不进入页面显示 (HTML 抓取的那次运行里才打开 HTML5) */
%let _h5 = %sysfunc(fileref(_sp_html));
%if &_h5 = 0 %then %do;
  ods html5 exclude all;
%end;

/* 1. 文本 */
ods listing file="&outdir./t_dm.txt";
proc report data=t_dm nowd;
  column trt n;
  define trt / display 'Planned Arm';
  define n   / display 'N';
run;
ods listing close;

/* 2. Word / RTF */
ods rtf file="&outdir./t_dm.rtf" style=journal bodytitle;
proc report data=t_dm nowd;
  column trt n;
  define trt / display 'Planned Arm';
  define n   / display 'N';
run;
ods rtf close;

/* 3. PDF */
ods pdf file="&outdir./t_dm.pdf" style=journal;
proc report data=t_dm nowd;
  column trt n;
  define trt / display 'Planned Arm';
  define n   / display 'N';
run;
ods pdf close;

/* 4. 图形 (PNG 写入 &outdir) */
ods listing gpath="&outdir.";
ods graphics / imagename='f_age' imagefmt=png width=10in height=7in;
proc sgplot data=adam.adsl;
  where saffl = 'Y';
  vbox age / category=arm;
run;

%if &_h5 = 0 %then %do;
  ods html5 exclude none;
%end;

/* 5. 检查产出文件 (对应 R 的 list.files) */
data out_files;
  length fname $20;
  if fileexist("&outdir./f_age.png") then do; fname = 'f_age.png'; output; end;
  if fileexist("&outdir./t_dm.pdf")  then do; fname = 't_dm.pdf';  output; end;
  if fileexist("&outdir./t_dm.rtf")  then do; fname = 't_dm.rtf';  output; end;
  if fileexist("&outdir./t_dm.txt")  then do; fname = 't_dm.txt';  output; end;
run;

title 'Output files';
proc print data=out_files label noobs;
  var fname;
  label fname = 'File';
run;
title;
