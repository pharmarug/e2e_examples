proc sort data=sdtm.dm out=dm(keep=usubjid arm age sex);
  by usubjid;
run;
proc sort data=sdtm.ae out=ae;
  by usubjid;
run;

data ae_dm;
  merge ae(in=a) dm(in=b);
  by usubjid;
  if a;
run;

proc print data=ae_dm(obs=6) noobs;
  var usubjid aedecod arm age sex;
run;
