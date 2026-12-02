proc sort data=sdtm.vs out=vs_s; by usubjid; run;
proc sort data=sdtm.dm out=dm_s(keep=usubjid arm); by usubjid; run;

data sysbp;
  merge vs_s(in=a where=(vstestcd='SYSBP')) dm_s;
  by usubjid;
  if a;
run;

proc means data=sysbp n mean std min max maxdec=1;
  class arm;
  var vsstresn;
run;
