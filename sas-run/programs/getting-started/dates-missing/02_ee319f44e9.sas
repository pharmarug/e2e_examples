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
