proc sql;
  select paramcd,
         count(*) as n,
         sum(cnsr = 0) as events,
         sum(cnsr = 1) as censored,
         sum(adt < startdt) as bad_dates
  from adtte
  group by paramcd
  order by paramcd;
quit;

ods select censoredsummary quartiles;
proc lifetest data=adtte(where=(paramcd = 'TTAE'))
              plots=none;
  time aval * cnsr(1);
  strata trt01a;
run;
ods select all;
