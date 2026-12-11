data adtte_os;
  set adam.adtte;
  where paramcd = 'OS';
run;

/*---- KM 估计、Log-rank、90 天生存率 ----*/
ods exclude all;                       /* 中间过程输出不展示, 只留最终 REPORT */
ods output CensoredSummary = cens      /* 事件/删失数 */
           Quartiles       = quart     /* 中位数 + 95% CI */
           HomTests        = logrank   /* Log-rank p 值 */
           ProductLimitEstimates = km; /* KM 生存率 / Greenwood SE */
proc lifetest data=adtte_os method=km timelist=90 reduceout;
  time aval * cnsr(1);
  strata arm / test=logrank;
run;

/*---- Cox 比例风险模型: HR + 95% CI (vs Placebo) ----*/
ods output HazardRatios = hr;
proc phreg data=adtte_os;
  class arm(ref='Placebo') / param=ref;
  model aval * cnsr(1) = arm / ties=efron rl;
  hazardratio arm / diff=ref;
run;

/*---- 两两 Log-rank (每个剂量组 vs Placebo) ----*/
%macro lr(trt=, out=);
  ods output HomTests = &out;
  proc lifetest data=adtte_os(where=(arm in ('Placebo' "&trt")));
    time aval * cnsr(1);
    strata arm / test=logrank;
  run;
%mend lr;
%lr(trt=Xanomeline Low Dose,  out=lr_low);
%lr(trt=Xanomeline High Dose, out=lr_high);
ods exclude none;

/*---- 90 天: 在险人数 / 生存率 / 随访范围 ----*/
proc sql noprint;
  create table nrisk as
  select arm, count(usubjid) as nrisk
  from adtte_os
  where aval >= 90                   /* 同 R n.risk: aval >= 90 */
  group by arm;

  create table km90 as
  select ARM, Survival, StdErr
  from km
  where Timelist > .;                /* timelist 行 */

  create table rng as
  select a.arm, min(a.aval) as minav, max(a.aval) as maxav,
         max(case when a.aval = b.minav then a.cnsr else . end) as minc,
         max(case when a.aval = b.maxav then a.cnsr else . end) as maxc
  from adtte_os a,
       (select arm, min(aval) as minav, max(aval) as maxav
          from adtte_os group by arm) b
  where a.arm = b.arm
  group by a.arm, b.minav, b.maxav;

  create table qmed as
  select ARM, Estimate as md, LowerLimit as mdl, UpperLimit as mdu
  from quart where Percent = 50;

  create table qiqr as
  select a.ARM, a.Estimate as q25, b.Estimate as q75
  from quart(where=(Percent=25)) a
       join quart(where=(Percent=75)) b on a.ARM = b.ARM;

  create table tte_arm as
  select c.ARM, c.Total, c.Failed,
         k.Survival, k.StdErr, n.nrisk,
         r.minav, r.maxav, r.minc, r.maxc,
         q.md, q.mdl, q.mdu, i.q25, i.q75
  from cens(where=(control_var ne '-')) c
       left join km90  k on k.ARM = c.ARM
       left join nrisk n on n.ARM = c.ARM
       left join rng   r on r.ARM = c.ARM
       left join qmed  q on q.ARM = c.ARM
       left join qiqr  i on i.ARM = c.ARM;

  select ProbChiSq into :p_low  trimmed from lr_low;
  select ProbChiSq into :p_high trimmed from lr_high;
  select Total into :ntt_p trimmed from cens where ARM = 'Placebo';
  select Total into :ntt_l trimmed from cens where ARM = 'Xanomeline Low Dose';
  select Total into :ntt_h trimmed from cens where ARM = 'Xanomeline High Dose';
quit;

/*---- 每臂统计量行 ----*/
data rows_a;
  set tte_arm;
  length label $45 tsh $8 value $30;
  if ARM = 'Placebo' then tsh = 'PLACEBO';
  else if ARM = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';

  ord = 1; label = 'Patients with event (%)';
  if Failed = 0 then value = '0';
  else value = strip(put(Failed, 3.)) || ' (' ||
               strip(put(Failed / Total * 100, 5.1)) || '%)';
  output;

  ord = 3; label = '  Median';
  if missing(md) then value = 'NA'; else value = strip(put(md, 8.1));
  output;

  ord = 4; label = '    95% CI';
  if missing(md) then value = 'NA';
  else value = '(' || strip(put(mdl, 7.1)) || ', ' ||
               strip(put(mdu, 7.1)) || ')';
  output;

  ord = 5; label = '  25% and 75%-ile';
  if missing(q25) and missing(q75) then value = 'NA';
  else value = strip(put(q25, 6.1)) || ', ' || strip(put(q75, 6.1));
  output;

  ord = 6; label = '  Range';
  value = strip(put(minav, 8.1)) || ' to ' || strip(put(maxav, 8.1));
  if minc = 1 or maxc = 1 then value = strip(value) || ' {1}';
  output;

  ord = 12; label = '  Patients remaining at risk';
  value = strip(put(nrisk, 3.));
  output;

  ord = 13; label = '  Event Free Rate (%)';
  value = strip(put(Survival * 100, 6.2));
  output;

  ord = 14; label = '  95% CI';
  lo = max(0, Survival - 1.96 * StdErr);
  hi = min(1, Survival + 1.96 * StdErr);
  value = '(' || strip(put(lo * 100, 6.2)) || ', ' ||
          strip(put(hi * 100, 6.2)) || ')';
  output;
  keep ord label tsh value;
run;

/*---- 两两比较行: Log-rank p + HR (vs Placebo) ----*/
data hr2;
  set hr;
  length tsh $8;
  if index(Description, 'High') > 0 then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
run;

data rows_pair;
  set hr2;
  length label $45 value $30;
  if tsh = 'XAN_LOW' then pv = &p_low; else pv = &p_high;

  ord = 8; label = '  p-value (log-rank)';
  value = strip(put(pv, 6.4));
  output;

  ord = 9; label = '  Hazard Ratio';
  if HazardRatio < 0.005 then value = '<0.01';
  else value = strip(put(HazardRatio, 5.2));
  output;

  ord = 10; label = '    95% CI';
  if missing(WaldUpper) or WaldUpper > 999
    then value = '(' || strip(put(WaldLower, 5.2)) || ', Inf)';
  else value = '(' || strip(put(WaldLower, 5.2)) || ', ' ||
               strip(put(WaldUpper, 5.2)) || ')';
  output;
  keep ord label tsh value;
run;

/*---- 90 天率差 (Low/High vs Placebo), Wald CI + 正态 Z 检验 ----*/
proc sql;
  create table diff_s as
  select a.ARM, a.Survival as s1, a.StdErr as se1,
         p.Survival as s0, p.StdErr as se0
  from tte_arm a, tte_arm p
  where a.ARM ne 'Placebo' and p.ARM = 'Placebo';
quit;

data rows_diff;
  set diff_s;
  length label $45 tsh $8 value $30;
  if ARM = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  d   = (s1 - s0) * 100;
  sed = 100 * sqrt(se1**2 + se0**2);
  z   = (s1 - s0) / sqrt(se1**2 + se0**2);
  pv  = 2 * (1 - probnorm(abs(z)));

  ord = 15; label = '  Difference in Event Free Rate';
  value = strip(put(d, 6.2));
  output;

  ord = 16; label = '    95% CI';
  value = '(' || strip(put(d - 1.96 * sed, 7.2)) || ', ' ||
          strip(put(d + 1.96 * sed, 7.2)) || ')';
  output;

  ord = 17; label = '    p-value (Z-test)';
  value = strip(put(pv, 6.4));
  output;
  keep ord label tsh value;
run;

/*---- 章节标题行 (各列留空) ----*/
data rows_hdr;
  length label $45 tsh $8 value $30;
  value = '';
  do tsh = 'PLACEBO', 'XAN_LOW', 'XAN_HIGH';
    ord = 2;  label = 'Time to Event (Days)';  output;
    ord = 7;  label = 'Unstratified Analysis'; output;
    ord = 11; label = '90 Days';               output;
  end;
run;

data tte_rows;
  set rows_a rows_pair rows_diff rows_hdr;
run;

proc sort data=tte_rows; by ord label tsh; run;
proc transpose data=tte_rows out=tte_w(drop=_name_);
  by ord label;
  id tsh;
  var value;
run;

options ps=60 ls=160;
title1 'Table 14.2.5';
title2 'Time to Event Analysis - Overall Survival';
footnote1 '{1} - Censored observations: range minimum & maximum';
proc report data=tte_w nowd headline split='|';
  column ord label PLACEBO XAN_LOW XAN_HIGH;
  define ord   / order noprint;
  define label / display ' ' width=45;
  define PLACEBO  / display "Placebo|(N=&ntt_p)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&ntt_l)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&ntt_h)";
run;
title; footnote;
