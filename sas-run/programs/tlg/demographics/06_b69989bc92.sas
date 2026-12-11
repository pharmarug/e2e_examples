ods listing file="&outdir./t_dm.txt";
options ls=200 ps=60 nodate nonumber;
title1 'Table 14.1.1';
title2 'Summary of Demographics';
footnote1 'Source: ADSL; Safety Population';
proc report data=final nowd headline split='|';
  column ord stat PLACEBO XAN_HIGH XAN_LOW TOTAL;
  define ord      / order noprint;
  define stat     / display ' ';
  define PLACEBO  / display 'Placebo|(N=86)';
  define XAN_HIGH / display 'Xanomeline High Dose|(N=84)';
  define XAN_LOW  / display 'Xanomeline Low Dose|(N=84)';
  define TOTAL    / display 'Total|(N=254)';
run;
title; footnote;
ods listing close;

/* 读回导出文件的前 12 行（类似 R 的 head(readLines())） */
filename _f "&outdir./t_dm.txt";
data t_dm_head;
  infile _f lrecl=200 truncover;
  input line $char200.;
  if _n_ > 12 then stop;
run;
filename _f clear;
ods listing;

proc print data=t_dm_head noobs;
  var line;
run;
