proc print data=sdtm.dm(obs=10) noobs;
  var usubjid arm age sex race;
run;
