data adae3;
  set adae2;
  if nmiss(astdt, trtsdt) = 0 then
    astdy = astdt - trtsdt + (astdt >= trtsdt);
  if nmiss(aendt, trtsdt) = 0 then
    aendy = aendt - trtsdt + (aendt >= trtsdt);
run;

proc print data=adae3(obs=6) noobs;
  var usubjid trtsdt astdt astdy aendt aendy;
run;
