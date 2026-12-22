data adae2;
  set adae1;
  length astdtf aendtf $1;

  /* ---- ASTDT: 插补到最早，但不早于 TRTSDT ---- */
  if length(aestdtc) >= 10 then
    astdt = input(substr(aestdtc, 1, 10), yymmdd10.);
  else if length(aestdtc) = 7 then do;
    astdt  = input(cats(aestdtc, '-01'), yymmdd10.);
    astdtf = 'D';
    /* 与首次给药同年同月：取 TRTSDT */
    if put(trtsdt, yymmd7.) = aestdtc then astdt = trtsdt;
  end;
  else if length(aestdtc) = 4 then do;
    astdt  = input(cats(aestdtc, '-01-01'), yymmdd10.);
    astdtf = 'M';
    if year(trtsdt) = input(aestdtc, 4.) then
      astdt = max(astdt, trtsdt);
  end;

  /* ---- AENDT: 插补到最晚，但不晚于 DTHDT / EOSDT ---- */
  if length(aeendtc) >= 10 then
    aendt = input(substr(aeendtc, 1, 10), yymmdd10.);
  else if length(aeendtc) = 7 then do;
    aendt  = intnx('month',
                   input(cats(aeendtc, '-01'), yymmdd10.), 0, 'e');
    aendtf = 'D';
  end;
  else if length(aeendtc) = 4 then do;
    aendt  = mdy(12, 31, input(aeendtc, 4.));
    aendtf = 'M';
  end;
  if not missing(aendt) and aendtf ne ' ' then
    aendt = min(aendt, dthdt, eosdt);

  /* ---- 持续时间（天）---- */
  if nmiss(astdt, aendt) = 0 then do;
    adurn = aendt - astdt + 1;
    aduru = 'DAYS';
  end;
  format astdt aendt date9.;
run;

/* 只看发生过插补的记录，与 R 的 filter(!is.na(ASTDTF) | !is.na(AENDTF)) 一致 */
data adae_imp;
  set adae2;
  where not missing(astdtf) or not missing(aendtf);
run;

proc print data=adae_imp(obs=6) noobs;
  var usubjid aestdtc astdt astdtf aeendtc aendt aendtf adurn;
run;
