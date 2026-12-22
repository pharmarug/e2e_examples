data dm2;
  set sdtm.dm;
  if length(rfstdtc) >= 10 then
    rfstdt = input(substr(rfstdtc, 1, 10), yymmdd10.);
  if length(rfendtc) >= 10 then
    rfendt = input(substr(rfendtc, 1, 10), yymmdd10.);
  if nmiss(rfstdt, rfendt) = 0 then
    trtdurd = rfendt - rfstdt + 1;
  format rfstdt rfendt date9.;
run;

proc print data=dm2(obs=6) noobs;
  var usubjid rfstdtc rfstdt rfendt trtdurd;
run;
