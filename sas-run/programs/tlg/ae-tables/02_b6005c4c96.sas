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

/* 行 = 标志 × 治疗组；n (%) 的分母用 bign (ADSL 人数) */
proc sort data=bign; by trt01a; run;

data fl_long;
  merge n_fl bign;
  by trt01a;
  length label $40 tsh $8 value $20;
  array fl[*] fl_teae fl_ser fl_rel fl_sev fl_dth;
  array lb[5] $40 _temporary_
    ('  Any TEAE' '  Serious TEAE' '  Related TEAE' '  Severe TEAE'
     '  TEAE with fatal outcome');
  if trt01a = 'Placebo' then tsh = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  do ord = 1 to 5;
    n = fl[ord];
    label = lb[ord];
    if n = 0 then value = '0';
    else value = strip(put(n, 3.)) || ' (' ||
                 strip(put(n / bign * 100, 5.1)) || '%)';
    output;
  end;
  keep ord label tsh value;
run;

/* 节标题行: 各列留空 */
data fl_hdr;
  length label $50 tsh $8 value $20;
  label = 'Total number of subjects with at least one';
  value = '';
  do tsh = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW';
    ord = 0;
    output;
  end;
run;

data fl_all;
  set fl_hdr fl_long;
run;

proc sort data=fl_all; by ord tsh; run;

proc transpose data=fl_all out=fl_w(drop=_name_);
  by ord label;
  id tsh;
  var value;
run;

proc report data=fl_w nowd headline split='|';
  column ord label PLACEBO XAN_HIGH XAN_LOW;
  define ord      / order noprint;
  define label    / display ' ' width=44;
  define PLACEBO  / display "Placebo|(N=&n1)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&n2)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&n3)";
run;
