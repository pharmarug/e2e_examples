/* 三个访视全部加入, 基线 CHG 缺失 (R 中留空) */
data advs_all;
  set adam.advs;
  where saffl = 'Y' and paramcd in ('SYSBP' 'DIABP')
        and atpt = 'AFTER LYING DOWN FOR 5 MINUTES'
        and missing(dtype)
        and avisit in ('Baseline' 'Week 12' 'Week 24');
run;

proc sort data=advs_all;
  by paramcd param avisitn avisit;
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

proc means data=advs_all nway noprint;
  by paramcd param avisitn avisit;
  class trt01a;
  var aval chg;
  output out=vs_s
         n(aval chg)=n_aval n_chg
         mean(aval chg)=m_aval m_chg
         std(aval chg)=s_aval s_chg
         median(aval chg)=md_aval md_chg
         min(aval chg)=mn_aval mn_chg
         max(aval chg)=mx_aval mx_chg;
run;

/* 统计量 × (组, AVAL/CHG) → 长表, 每个统计量一行 */
data vs_c;
  set vs_s;
  length stat $12 tsh $8 v_aval v_chg $30;
  if trt01a = 'Placebo' then tsh = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  av = avisit;
  ord = 1; stat = 'n';
  v_aval = strip(put(n_aval, 3.));
  v_chg  = strip(put(n_chg, 3.));          /* 基线显示 0 */
  output;
  ord = 2; stat = 'Mean (SD)';
  v_aval = strip(put(m_aval, 5.1)) || ' (' || strip(put(s_aval, 6.2)) || ')';
  if n_chg > 0
    then v_chg = strip(put(m_chg, 5.1)) || ' (' || strip(put(s_chg, 6.2)) || ')';
  else v_chg = '';                         /* 基线变化值留空 */
  output;
  ord = 3; stat = 'Median';
  v_aval = strip(put(md_aval, 5.1));
  if n_chg > 0 then v_chg = strip(put(md_chg, 5.1)); else v_chg = '';
  output;
  ord = 4; stat = 'Min - Max';
  v_aval = strip(put(mn_aval, 5.1)) || ' - ' || strip(put(mx_aval, 5.1));
  if n_chg > 0
    then v_chg = strip(put(mn_chg, 5.1)) || ' - ' || strip(put(mx_chg, 5.1));
  else v_chg = '';
  output;
  keep paramcd param avisit av ord stat tsh v_aval v_chg;
run;

/* 参数 / 访视标题行 */
proc sort data=vs_s out=lst nodupkey; by paramcd param avisit; run;
data hdr;
  set lst;
  by paramcd;
  length av $16 label $40 stat $12 tsh $8 v_aval v_chg $30;
  v_aval = ''; v_chg = ''; label = '';
  if first.paramcd then do;
    av = ''; ord = 0; label = param;
    do tsh = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW'; output; end;
  end;
  av = avisit; ord = 0; label = '  ' || avisit;
  do tsh = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW'; output; end;
  keep paramcd param av ord label tsh v_aval v_chg;
run;

data rows;
  set hdr vs_c(rename=(stat=st));
  if not missing(st) then label = '    ' || st;  /* hdr 行沿用已有 label */
run;

proc sort data=rows; by paramcd av ord tsh; run;
data rows2;
  set rows;
  by paramcd av;
  retain p_ord a_ord;
  if _n_ = 1 then do; p_ord = 0; a_ord = 0; end;
  if first.paramcd then do; p_ord = p_ord + 1; a_ord = 0; end;
  if av ne '' and first.av then a_ord = a_ord + 1;
run;

/* 转置: 每组一行 × AVAL/CHG 两列 */
proc sort data=rows2; by p_ord a_ord ord label tsh; run;
proc transpose data=rows2 out=vs_w(drop=_name_);
  by p_ord a_ord ord label;
  id tsh;
  var v_aval;
run;
proc transpose data=rows2 out=vs_w2(drop=_name_);
  by p_ord a_ord ord label;
  id tsh;
  var v_chg;
run;
data vs_final;
  merge vs_w(rename=(PLACEBO=c_aval_p XAN_HIGH=c_aval_h XAN_LOW=c_aval_l))
        vs_w2(rename=(PLACEBO=c_chg_p XAN_HIGH=c_chg_h XAN_LOW=c_chg_l));
  by p_ord a_ord ord label;
run;

options ps=60 ls=200;
title1 'Table 14.2.2';
title2 'Vital Signs - Value at Visit and Change from Baseline';
proc report data=vs_final nowd headline split='|';
  column p_ord a_ord ord label
         ("Placebo|(N=&n1)" c_aval_p c_chg_p)
         ("Xanomeline High Dose|(N=&n2)" c_aval_h c_chg_h)
         ("Xanomeline Low Dose|(N=&n3)" c_aval_l c_chg_l);
  define p_ord / order noprint;
  define a_ord / order noprint;
  define ord   / order noprint;
  define label / display ' ' width=35;
  define c_aval_p / display 'Value|at Visit' width=16;
  define c_chg_p  / display 'Change from|Baseline' width=16;
  define c_aval_h / display 'Value|at Visit' width=16;
  define c_chg_h  / display 'Change from|Baseline' width=16;
  define c_aval_l / display 'Value|at Visit' width=16;
  define c_chg_l  / display 'Change from|Baseline' width=16;
run;
title;
