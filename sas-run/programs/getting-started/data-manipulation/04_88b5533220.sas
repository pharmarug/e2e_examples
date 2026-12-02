proc sort data=sdtm.ae out=ae_sorted;
  by usubjid aestdtc;
run;

proc sort data=sdtm.ae out=ae_sorted2;
  by usubjid descending aesev;
run;
