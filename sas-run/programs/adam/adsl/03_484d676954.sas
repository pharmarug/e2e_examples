data ex_ext;
  set sdtm.ex;
  /* 只保留有效剂量：活性药 >0 或 安慰剂 0 */
  where exdose > 0 or
        (exdose = 0 and index(upcase(extrt), 'PLACEBO') > 0);
  /* ISO 8601 -> 数值日期（不插补日期） */
  if length(exstdtc) >= 10 then
    exstdt = input(substr(exstdtc, 1, 10), yymmdd10.);
  if length(exendtc) >= 10 then
    exendt = input(substr(exendtc, 1, 10), yymmdd10.);
  format exstdt exendt date9.;
run;
