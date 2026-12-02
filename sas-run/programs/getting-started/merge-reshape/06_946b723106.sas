proc sort data=sdtm.vs out=vs;
  by usubjid visitnum vstptnum;
  where vstestcd in ('SYSBP' 'DIABP' 'PULSE');
run;

proc transpose data=vs out=vs_wide(drop=_name_ _label_);
  by usubjid visitnum vstptnum;
  id vstestcd;
  var vsstresn;
run;
