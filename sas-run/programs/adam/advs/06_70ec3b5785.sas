proc sort data=advs5(where=(not missing(avisitn))) out=anl;
  by usubjid paramcd avisitn atptn adt vsseq;
run;

data anl(keep=usubjid paramcd avisitn atptn vsseq anl01fl);
  set anl;
  by usubjid paramcd avisitn atptn adt vsseq;
  length anl01fl $1;
  if last.atptn then do; anl01fl = 'Y'; output; end;
run;

proc sort data=advs5; by usubjid paramcd avisitn atptn vsseq; run;

/* ADAM 库在运行环境是只读的，成品放 WORK */
data advs6;
  merge advs5(in=a) anl;
  by usubjid paramcd avisitn atptn vsseq;
  if a;
run;

proc sql;
  select 'FALSE' as avisit_present, 'NA' as anl01fl, count(*) as n
    from advs6 where missing(avisit)
  union all
  select 'TRUE', 'Y', count(*)
    from advs6 where not missing(avisit) and anl01fl = 'Y';
quit;
