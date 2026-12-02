proc means data=adam.adsl(where=(saffl='Y'))
           n mean std median min max maxdec=1 nway;
  class sex arm;
  var age;
run;
