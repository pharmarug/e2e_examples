data ex_dtm;
  set sdtm.ex;
  length _dtc $19;
  /* 只有日期时补 T00:00:00；有 HH:MM 时补 :00 */
  if length(exstdtc) = 10 then _dtc = cats(exstdtc, 'T00:00:00');
  else if length(exstdtc) = 16 then _dtc = cats(exstdtc, ':00');
  else _dtc = exstdtc;
  exstdtm = input(_dtc, ?? e8601dt19.);
  format exstdtm e8601dt19.;
  drop _dtc;
run;

proc print data=ex_dtm(obs=3) noobs;
  var usubjid exstdtc exstdtm;
run;
