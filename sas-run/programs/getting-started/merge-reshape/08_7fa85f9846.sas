data endpoints;
  input USUBJID $ PFS OS;  /* _NAME_ 保留变量名大小写 */
  datalines;
001 120 365
002  85 200
;
run;

proc transpose data=endpoints
               out=endpoints_long(rename=(col1=aval))
               name=paramcd;
  by usubjid;
  var PFS OS;
run;
