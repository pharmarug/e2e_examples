data adae4;
  set adae3;
  length trtemfl $1;
  if not missing(astdt) and not missing(trtsdt) and
     trtsdt <= astdt <= trtedt + 30 then trtemfl = 'Y';
run;
