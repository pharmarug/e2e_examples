data adae_f;
  set adam.adae;
  where saffl = 'Y' and trtemfl = 'Y';
  fl_teae = 1;
  fl_ser  = (aeser  = 'Y');
  fl_rel  = (arel in ('POSSIBLE' 'PROBABLE'));
  fl_sev  = (asev   = 'SEVERE');
  fl_dth  = (aesdth = 'Y');
run;

/* 每个受试者每个标志取最大值 = 是否至少发生一次 */
proc means data=adae_f nway noprint;
  class trt01a usubjid;
  var fl_:;
  output out=subj_fl(drop=_type_ _freq_) max=;
run;

proc means data=subj_fl nway noprint;
  class trt01a;
  var fl_:;
  output out=n_fl(drop=_type_ _freq_) sum=;
run;
/* ...再与 bign 合并计算百分比、转置、PROC REPORT... */
