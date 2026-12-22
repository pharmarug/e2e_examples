proc format;
  invalue trtn
    'Placebo'              = 0
    'Xanomeline Low Dose'  = 54
    'Xanomeline High Dose' = 81
    other                  = .;
run;

data adsl_trt;
  set adsl_base;
  length trt01p trt01a $40;
  trt01p  = arm;
  trt01a  = actarm;
  trt01pn = input(trt01p, trtn.);
  trt01an = input(trt01a, trtn.);
run;

proc freq data=adsl_trt;
  tables trt01pn*trt01p*trt01an*trt01a / list missing nocum nopercent;
run;
