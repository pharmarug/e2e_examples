data ae_dates;
  set sdtm.ae;
  length _st _en $10;
  /* 开始日期：缺日补 01，缺月补 01-01 */
  select (length(aestdtc));
    when (10) _st = aestdtc;
    when (7)  _st = cats(aestdtc, '-01');
    when (4)  _st = cats(aestdtc, '-01-01');
    otherwise _st = '';
  end;
  aestdt = input(_st, ?? yymmdd10.);

  /* 结束日期：缺日补月末，缺月补 12-31 */
  select (length(aeendtc));
    when (10) aeendt = input(aeendtc, yymmdd10.);
    when (7)  aeendt = intnx('month',
                input(cats(aeendtc,'-01'), yymmdd10.), 0, 'e');
    when (4)  aeendt = mdy(12, 31, input(aeendtc, 4.));
    otherwise aeendt = .;
  end;
  format aestdt aeendt date9.;
  drop _st _en;
run;

/* 保序去重：等价于 R 的 distinct()，再取前 6 行同 head(6) */
data ae_imp;
  set ae_dates;
  where length(aestdtc) < 10;
  if _n_ = 1 then do;
    dcl hash h();
    h.definekey('aestdtc', 'aestdt', 'aeendtc', 'aeendt');
    h.definedone();
  end;
  if h.check() ne 0 then do;
    h.add();
    output;
  end;
run;

proc print data=ae_imp(obs=6) noobs;
  var aestdtc aestdt aeendtc aeendt;
run;
