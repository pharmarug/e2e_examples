data advs5;
  set advs4;
  /* 只对基线后访视计算 */
  if avisitn > 0 and nmiss(aval, base) = 0 then do;
    chg = aval - base;
    if base ne 0 then pchg = chg / base * 100;
  end;
run;
