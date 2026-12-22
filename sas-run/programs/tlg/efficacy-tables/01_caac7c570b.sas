data advs_f;
  set adam.advs;
  where saffl = 'Y' and paramcd in ('SYSBP' 'DIABP')
        and atpt = 'AFTER LYING DOWN FOR 5 MINUTES'
        and missing(dtype)
        and avisit in ('Week 12' 'Week 24')
        and not missing(chg);
run;

/* 列标题用 ADSL 大 N */
proc sql noprint;
  select count(distinct usubjid) into :n1 trimmed
  from adam.adsl where saffl = 'Y' and trt01a = 'Placebo';
  select count(distinct usubjid) into :n2 trimmed
  from adam.adsl where saffl = 'Y' and trt01a = 'Xanomeline High Dose';
  select count(distinct usubjid) into :n3 trimmed
  from adam.adsl where saffl = 'Y' and trt01a = 'Xanomeline Low Dose';
quit;

proc sort data=advs_f;
  by paramcd param avisitn avisit;
run;

proc means data=advs_f nway noprint;
  by paramcd param avisit;
  class trt01a;
  var chg;
  output out=chg_s n=n mean=mean std=sd
         median=median min=min max=max;
run;

/* 每个统计量一行 (与 R 的行列布局一致) */
data chg_c;
  set chg_s;
  length stat $12 tsh $8 value $30;
  if trt01a = 'Placebo' then tsh = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  av = avisit;
  ord = 1; stat = 'n';
  value = strip(put(n, 3.));                                    output;
  ord = 2; stat = 'Mean (SD)';
  value = strip(put(mean, 6.1)) || ' (' || strip(put(sd, 6.1)) || ')'; output;
  ord = 3; stat = 'Median';
  value = strip(put(median, 6.1));                              output;
  ord = 4; stat = 'Min, Max';
  value = strip(put(min, 6.1)) || ' - ' || strip(put(max, 6.1)); output;
  keep paramcd param avisit av ord stat tsh value;
run;

/* 参数 / 访视标题行 (各列留空) */
proc sort data=chg_s out=lst nodupkey; by paramcd param avisit; run;
data hdr;
  set lst;
  by paramcd;
  length av $16 label $40 stat $12 tsh $8 value $30;
  value = '';
  if first.paramcd then do;
    av = ''; ord = 0; stat = ''; label = param;
    do tsh = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW'; output; end;
  end;
  av = avisit; ord = 0; stat = ''; label = '  ' || avisit;
  do tsh = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW'; output; end;
  keep paramcd param av ord label tsh value;
run;

data rows;
  set hdr chg_c(rename=(stat=st));
  if not missing(st) then label = '    ' || st;  /* hdr 行沿用已有 label */
  av2 = av;   /* 避免 av 为空导致的排序问题 */
  keep paramcd param av ord label tsh value;
run;

/* 输出顺序: 参数 → 访视 → 统计量 */
proc sort data=rows; by paramcd av ord tsh; run;
data rows2;
  set rows;
  by paramcd av;
  retain p_ord a_ord;
  if _n_ = 1 then do; p_ord = 0; a_ord = 0; end;
  if first.paramcd then do; p_ord = p_ord + 1; a_ord = 0; end;
  if av ne '' and first.av then a_ord = a_ord + 1;
  keep p_ord a_ord ord label tsh value;
run;

proc sort data=rows2; by p_ord a_ord ord label tsh; run;
proc transpose data=rows2 out=chg_w(drop=_name_);
  by p_ord a_ord ord label;
  id tsh;
  var value;
run;

options ps=60;
title1 'Table 14.2.1';
title2 'Summary of Vital Signs - Change from Baseline';
proc report data=chg_w nowd headline split='|';
  column p_ord a_ord ord label PLACEBO XAN_HIGH XAN_LOW;
  define p_ord / order noprint;
  define a_ord / order noprint;
  define ord   / order noprint;
  define label / display ' ' width=34;
  define PLACEBO  / display "Placebo|(N=&n1)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&n2)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&n3)";
run;
title;
