data adae;
  set ae_dates;
  length astdtf $1;
  astdt = aestdt;
  if      length(aestdtc) = 7 then astdtf = 'D';
  else if length(aestdtc) = 4 then astdtf = 'M';
  format astdt date9.;
run;

data adae_imp;
  set adae;
  where not missing(astdtf);
  if _n_ = 1 then do;
    dcl hash h();
    h.definekey('aestdtc', 'astdt', 'astdtf');
    h.definedone();
  end;
  if h.check() ne 0 then do;
    h.add();
    output;
  end;
run;

proc print data=adae_imp(obs=6) noobs;
  var aestdtc astdt astdtf;
run;
