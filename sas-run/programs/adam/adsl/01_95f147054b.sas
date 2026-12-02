/* [sas-run] SDTM 库已由运行器定义 */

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
