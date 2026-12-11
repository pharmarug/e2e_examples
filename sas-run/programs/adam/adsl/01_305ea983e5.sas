data adsl_base;
  set sdtm.dm(keep=studyid usubjid subjid siteid arm armcd
                   actarm actarmcd age ageu sex race ethnic
                   country dthfl dthdtc rfstdtc rfendtc);
  where not missing(arm) and arm ne 'Screen Failure';
run;

proc sql noprint;
  select count(*) into :n_adsl trimmed from adsl_base;
quit;
%put NOTE: ADSL subjects = &n_adsl;

proc sql;
  select count(*) as n_adsl from adsl_base;
quit;
