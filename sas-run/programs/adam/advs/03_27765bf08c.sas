data advs3;
  set advs2;
  length avisit $20;
  if visit = 'BASELINE' then do;
    avisit  = 'Baseline';
    avisitn = 0;
  end;
  else if prxmatch('/^WEEK \d+$/', strip(visit)) then do;
    avisitn = input(scan(visit, 2, ' '), best.);
    avisit  = catx(' ', 'Week', avisitn);
  end;
run;

proc sql;
  create table v3_cnt as
  select visitnum, visit, avisitn, avisit, count(*) as n
  from advs3
  group by visitnum, visit, avisitn, avisit
  order by visitnum, visit, avisitn, avisit;
quit;

proc print data=v3_cnt(obs=8) noobs;
run;
