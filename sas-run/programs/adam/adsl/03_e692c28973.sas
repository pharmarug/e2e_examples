data ex_ext;
  set sdtm.ex;
  /* 只保留有效剂量：活性药 >0 或 安慰剂 0 */
  where exdose > 0 or
        (exdose = 0 and index(upcase(extrt), 'PLACEBO') > 0);
  /* ISO 8601 -> 数值日期时间；日期完整时时间补 00:00:00（标志 H） */
  length exsttmf $1;
  if length(exstdtc) >= 10 then do;
    exstdt  = input(substr(exstdtc, 1, 10), yymmdd10.);
    exstdtm = dhms(exstdt, 0, 0, 0);
    exsttmf = 'H';
  end;
  if length(exendtc) >= 10 then do;
    exendt  = input(substr(exendtc, 1, 10), yymmdd10.);
    exendtm = dhms(exendt, 23, 59, 59);  /* R 侧 time_imputation="last" */
  end;
  format exstdt exendt date9. exstdtm e8601dt19.;
run;

proc print data=ex_ext(obs=3) noobs;
  var usubjid extrt exdose exstdtc exstdt exsttmf;
run;
