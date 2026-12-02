proc lifetest data=adtte_os method=km;
  time aval * cnsr(1);
  strata arm;
run;
