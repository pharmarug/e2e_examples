%macro assert(cond=, msg=);
  %if not (&cond) %then %put ERROR: [ASSERT] &msg;
  %else %put NOTE: [ASSERT] passed: &msg;
%mend assert;

proc sql noprint;
  select count(*)            into :nsaf  trimmed
    from adam.adsl where saffl = 'Y';
  select count(*)            into :nmiss trimmed
    from adam.adsl where saffl = 'Y' and missing(trt01a);
  select count(*)            into :nbad  trimmed
    from adam.adsl where trtedt > . and trtedt < trtsdt;
  select count(distinct usubjid) - count(*) into :ndup trimmed
    from adam.adsl;
quit;

%assert(cond=%eval(&nsaf = 254),  msg=Safety population = 254);
%assert(cond=%eval(&nmiss = 0),   msg=No missing TRT01A in SAF);
%assert(cond=%eval(&nbad = 0),    msg=TRTSDT <= TRTEDT);
%assert(cond=%eval(&ndup = 0),    msg=USUBJID is unique);
