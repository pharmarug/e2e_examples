proc means data=sdtm.dm n mean std min median max maxdec=1;
  var age;
run;

proc means data=sdtm.dm n mean std maxdec=1;
  class arm;
  var age;
run;
