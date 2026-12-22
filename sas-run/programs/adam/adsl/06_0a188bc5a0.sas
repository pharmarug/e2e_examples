proc sort data=sdtm.ds(where=(dsdecod='RANDOMIZED'))
          out=rand(keep=usubjid) nodupkey;
  by usubjid;
run;

proc sort data=ex_ext(keep=usubjid) out=dosed nodupkey;
  by usubjid;
run;

data adsl_pop;
  merge adsl_demo(in=a) rand(in=r) dosed(in=d);
  by usubjid;
  if a;
  length ittfl saffl $1;
  ittfl = ifc(r, 'Y', 'N');
  saffl = ifc(d, 'Y', 'N');
run;

proc freq data=adsl_pop;
  tables trt01a*ittfl*saffl / list missing nocum nopercent;
run;
