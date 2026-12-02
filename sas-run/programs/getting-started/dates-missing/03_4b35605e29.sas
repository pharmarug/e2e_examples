data adae;
  set ae_dates;
  length astdtf $1;
  astdt = aestdt;
  if      length(aestdtc) = 7 then astdtf = 'D';
  else if length(aestdtc) = 4 then astdtf = 'M';
  format astdt date9.;
run;
