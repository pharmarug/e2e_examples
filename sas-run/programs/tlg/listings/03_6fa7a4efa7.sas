options ls=160 ps=100;

title1 'Listing 16.2.7.1';
title2 'Listing of Severe, Serious or Fatal TEAEs';
footnote1 'Source: ADAE';

proc printto print="&outdir./l_ae.txt" new; run;

/* 完整列表 (不截断), 输出重定向到 txt 文件; 报告本体不进 HTML5
   (R 端同样只显示导出行数统计) */
%let _h5 = %sysfunc(fileref(_sp_html));
%if &_h5 = 0 %then %do; ods html5 exclude all; %end;

proc report data=l_ae nowd headline headskip split='|' spacing=2;
  column trt01a usubjid aedecod asev aeser
         c_astdt c_aendt aeout arel;
  define trt01a  / order id 'Treatment'      width=20 flow;
  define usubjid / order id 'Subject ID'     width=12;
  define aedecod / display  'Preferred Term' width=30 flow;
  define asev    / display  'Severity';
  define aeser   / display  'Serious';
  define c_astdt / display  'Start Date';
  define c_aendt / display  'End Date';
  define aeout   / display  'Outcome'        width=20 flow;
  define arel    / display  'Causality';
  break after usubjid / skip;
run;

%if &_h5 = 0 %then %do; ods html5 exclude none; %end;
proc printto; run;
title; footnote;

/* 对应 R 的 readLines() + grepl(): 数总行数和标题出现次数 (= 页数) */
data _cnt;
  infile "&outdir./l_ae.txt" lrecl=400 end=eof;
  input;
  lines + 1;
  if index(_infile_, 'Listing 16.2.7.1') > 0 then pages + 1;
  if eof then output;
run;

proc print data=_cnt noobs;
  var lines pages;
run;
