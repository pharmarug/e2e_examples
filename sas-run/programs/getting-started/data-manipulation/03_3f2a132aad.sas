data dm_agegr;
  set sdtm.dm;
  length agegr1 $5;
  if      . < age < 65  then do; agegr1 = '<65';   agegr1n = 1; end;
  else if 65 <= age < 75 then do; agegr1 = '65-74'; agegr1n = 2; end;
  else if age >= 75      then do; agegr1 = '>=75';  agegr1n = 3; end;
run;

proc freq data=dm_agegr;
  tables agegr1n*agegr1 / list nocum;
run;
