proc sort data=adam.adsl(drop=trtsdt trtedt dthdt eosdt trt01p
                              trt01a saffl age sex race)
          out=adsl_rest;
  by studyid usubjid;
run;

/* ADAM 库在运行环境是只读的，成品放 WORK */
data adae_full;
  merge adae(in=a) adsl_rest;
  by studyid usubjid;
  if a;
run;

proc sql;
  select nobs, nvar
  from dictionary.tables
  where libname = 'WORK' and memname = 'ADAE_FULL';
quit;

/* TEAE 发生例数（受试者数），按实际治疗分组 —— 对应 R 的 pivot_wider */
proc sql;
  create table teae_cnt as
  select trt01a,
         count(distinct case when asev = 'MILD'     then usubjid end) as MILD,
         count(distinct case when asev = 'MODERATE' then usubjid end) as MODERATE,
         count(distinct case when asev = 'SEVERE'   then usubjid end) as SEVERE
  from adae_full
  where saffl = 'Y' and aoccifl = 'Y'
  group by trt01a
  order by trt01a;
quit;

proc print data=teae_cnt noobs;
run;
