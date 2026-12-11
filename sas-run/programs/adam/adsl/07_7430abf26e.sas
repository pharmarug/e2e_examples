data adsl_dth;
  set adsl_pop;
  length _dtc $10 dthdtf $1;
  _dtc = dthdtc;
  if length(_dtc) = 7 then do; _dtc = cats(_dtc, '-01'); dthdtf = 'D'; end;
  else if length(_dtc) = 4 then do;
    _dtc = cats(_dtc, '-01-01'); dthdtf = 'M';
  end;
  if not missing(dthdtc) then dthdt = input(_dtc, yymmdd10.);
  format dthdt date9.;
  drop _dtc;
run;

proc print data=adsl_dth noobs;
  where dthfl = 'Y';
  var usubjid dthfl dthdtc dthdt trtsdt;
run;
