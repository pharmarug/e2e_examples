data advs5;
  set advs4;
  /* 只对基线后访视计算 */
  if avisitn > 0 and nmiss(aval, base) = 0 then do;
    chg = aval - base;
    if base ne 0 then pchg = chg / base * 100;
  end;
  format pchg 10.6;
run;

data advs5_sel;
  set advs5;
  where usubjid = '01-701-1015' and paramcd = 'SYSBP'
        and atptn = 815 and avisitn > 0;
run;

proc sort data=advs5_sel; by adt; run;

proc print data=advs5_sel(obs=5) noobs;
  var avisit adt aval ablfl base chg pchg;
run;
