data l_lb;
  set adam.adlb;
  where saffl = 'Y' and paramcd in ('ALT' 'AST')
        and anrind = 'HIGH' and missing(dtype);
  length c_range $20;
  c_range = catx(' - ', put(anrlo, best.), put(anrhi, best.));
run;

proc sort data=l_lb;
  by param trt01a usubjid adt;
run;

options ls=132 ps=60;
title1 'Listing 16.2.8.1';
title2 'Listing of Laboratory Values Above ULN';
footnote1 'Source: ADLB';
/* (obs=10): 与 R 的 head(l_lb, 10) 对齐 */
proc report data=l_lb(obs=10) nowd headline split='|';
  by param;                 /* 每个参数单独一组/页 */
  column trt01a usubjid avisit adt aval c_range anrind;
  define trt01a  / order id 'Treatment';
  define usubjid / order id 'Subject ID';
  define avisit  / display 'Visit';
  define adt     / display 'Date' format=yymmdd10.;
  define aval    / display 'Result';
  define c_range / display 'Normal Range';
  define anrind  / display 'Flag';
run;
title; footnote;
