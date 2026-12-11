data advs2;
  set advs1;
  if length(vsdtc) >= 10 then
    adt = input(substr(vsdtc, 1, 10), yymmdd10.);
  if nmiss(adt, trtsdt) = 0 then
    ady = adt - trtsdt + (adt >= trtsdt);
  format adt date9.;
run;

proc print data=advs2(obs=3) noobs;
  var usubjid visit vsdtc adt trtsdt ady;
run;
