data adsl_demo;
  set adsl_dt;
  length agegr1 $5;
  if      . < age < 65 then do; agegr1 = '<65';  agegr1n = 1; end;
  else if age >= 65    then do; agegr1 = '>=65'; agegr1n = 2; end;

  select (race);
    when ('WHITE')                            racen = 1;
    when ('BLACK OR AFRICAN AMERICAN')        racen = 2;
    when ('AMERICAN INDIAN OR ALASKA NATIVE') racen = 3;
    when ('ASIAN')                            racen = 4;
    otherwise                                 racen = 99;
  end;
run;

proc freq data=adsl_demo;
  tables agegr1n*agegr1 racen*race / list missing nocum nopercent;
run;
