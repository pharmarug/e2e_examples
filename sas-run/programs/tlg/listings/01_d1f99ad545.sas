data l_ae;
  set adam.adae;
  where saffl = 'Y' and trtemfl = 'Y'
        and (aeser = 'Y' or aesdth = 'Y' or asev = 'SEVERE');
  length c_astdt c_aendt $10;
  c_astdt = put(astdt, yymmdd10.);
  c_aendt = put(aendt, yymmdd10.);
  keep trt01a usubjid aebodsys aedecod asev aeser
       c_astdt c_aendt aeout arel;
run;

proc sort data=l_ae;
  by trt01a usubjid c_astdt aedecod;
run;

options ls=160 ps=60;   /* 列总宽约 145，放得下全部 9 列 */
title1 'Listing 16.2.7.1';
title2 'Listing of Severe, Serious or Fatal TEAEs';
footnote1 'Source: ADAE';
footnote2 "Program: l_ae.sas  Run: %sysfunc(today(), yymmdd10.)";

/* (obs=12): 与 R 的 head(lsting, 12) 对齐; 完整列表见 19.3 的导出 */
proc report data=l_ae(obs=12) nowd headline headskip split='|' spacing=2;
  column trt01a usubjid aedecod asev aeser
         c_astdt c_aendt aeout arel;
  define trt01a  / order id 'Treatment'      width=20 flow;
  define usubjid / order id 'Subject ID'     width=12;
  define aedecod / display  'Preferred Term' width=30 flow;
  define asev    / display  'Severity'       width=8;
  define aeser   / display  'Serious'        width=7;
  define c_astdt / display  'Start Date';
  define c_aendt / display  'End Date';
  define aeout   / display  'Outcome'        width=20 flow;
  define arel    / display  'Causality'      width=12 flow;
  break after usubjid / skip;
run;
title; footnote;
