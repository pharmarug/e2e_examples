/*---- 分母: Big N ----*/
proc sql noprint;
  create table bign as
  select trt01a, count(distinct usubjid) as bign
  from adam.adsl
  where saffl = 'Y'
  group by trt01a;

  /* 各宏变量用于列标题 (N=xx) */
  select bign into :n1-:n3
  from bign order by trt01a;
quit;

/*---- 分子: 每类 AE 的受试者数 ----*/
%macro cnt(ord=, label=, cond=);
  proc sql;
    create table c&ord as
    select &ord as ord, "&label" as label length=60,
           b.trt01a, coalesce(a.n, 0) as n, b.bign
    from bign b
    left join
      (select trt01a, count(distinct usubjid) as n
       from adam.adae
       where saffl = 'Y' and trtemfl = 'Y' and &cond
       group by trt01a) a
    on a.trt01a = b.trt01a;
  quit;
%mend cnt;

%cnt(ord=1, label=%str(Any TEAE),              cond=1);
%cnt(ord=2, label=%str(Any serious TEAE),      cond=aeser='Y');
%cnt(ord=3, label=%str(TEAE leading to death), cond=aesdth='Y');

data overview;
  set c1-c3;
  length value $20 tsh $8;
  if trt01a = 'Placebo' then tsh = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  if n = 0 then value = '0';
  else value = strip(put(n, 3.)) || ' (' ||
               strip(put(n / bign * 100, 5.1)) || '%)';
run;

proc sort data=overview; by ord tsh; run;

proc transpose data=overview out=t_overview(drop=_name_);
  by ord label;
  id tsh;
  var value;
run;

options ps=60;
title1 'Table 14.3.1';
title2 'Overall Summary of Adverse Events';
footnote1 'Source: ADAE; Safety Population';
proc report data=t_overview nowd headline split='|';
  column ord label PLACEBO XAN_HIGH XAN_LOW;
  define ord      / order noprint;
  define label    / display ' ' width=40;
  define PLACEBO  / display "Placebo|(N=&n1)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&n2)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&n3)";
run;
title; footnote;
