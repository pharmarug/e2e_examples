data param_lookup;
  length vstestcd paramcd $8 param $40;
  infile datalines dlm='|';
  input vstestcd $ paramcd $ param $ paramn;
datalines;
SYSBP|SYSBP|Systolic Blood Pressure (mmHg)|1
DIABP|DIABP|Diastolic Blood Pressure (mmHg)|2
PULSE|PULSE|Pulse Rate (beats/min)|3
WEIGHT|WEIGHT|Weight (kg)|4
HEIGHT|HEIGHT|Height (cm)|5
TEMP|TEMP|Temperature (C)|6
;
run;

proc sql;
  create table advs1 as
  select v.*, s.trtsdt, s.trtedt, s.trt01p, s.trt01a,
         p.paramcd, p.param, p.paramn,
         v.vsstresn as aval,
         v.vstpt    as atpt length=40,
         v.vstptnum as atptn
  from sdtm.vs as v
       left join adam.adsl as s
         on v.studyid = s.studyid and v.usubjid = s.usubjid
       left join param_lookup as p
         on v.vstestcd = p.vstestcd
  order by usubjid, paramn, vsdtc;
quit;

proc freq data=advs1;
  tables paramn*paramcd*param / list missing nocum nopercent;
run;
