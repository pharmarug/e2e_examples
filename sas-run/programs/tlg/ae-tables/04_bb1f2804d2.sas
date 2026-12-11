/* 每个受试者的 0/1 指标 (全 Safety 人群, 无事件者为 0) */
proc sql noprint;
  create table ev_fl as
  select usubjid,
         max(trtemfl = 'Y') as fl_teae,
         max(trtemfl = 'Y' and aeser = 'Y') as fl_ser
  from adam.adae
  where saffl = 'Y'
  group by usubjid;

  create table subj_rd as
  select a.trt01a, a.usubjid,
         coalesce(e.fl_teae, 0) as fl_teae,
         coalesce(e.fl_ser, 0)  as fl_ser
  from adam.adsl a left join ev_fl e on a.usubjid = e.usubjid
  where a.saffl = 'Y' and a.trt01a in ('Xanomeline High Dose' 'Placebo');

  select count(distinct usubjid) into :nrd trimmed
  from subj_rd;
quit;

/* 两组比例差 (Wald 95% CI); 差异行 = 第一行(Placebo) - 第二行(High) */
ods exclude all;
proc freq data=subj_rd;
  tables trt01a * fl_teae / riskdiff(cl=wald column=2);
  ods output RiskDiffCol2 = rd_teae;
run;
proc freq data=subj_rd;
  tables trt01a * fl_ser / riskdiff(cl=wald column=2);
  ods output RiskDiffCol2 = rd_ser;
run;
ods exclude none;

/* n (%): 三个治疗组 */
data rd_counts;
  merge n_fl bign;
  by trt01a;
  length label $20 tsh $8 value $20;
  if trt01a = 'Placebo' then tsh = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then tsh = 'XAN_HIGH';
  else tsh = 'XAN_LOW';
  ord = 1; label = 'Any TEAE'; n = fl_teae;
  if n = 0 then value = '0';
  else value = strip(put(n, 3.)) || ' (' ||
               strip(put(n / bign * 100, 5.1)) || '%)';
  output;
  ord = 2; label = 'Any serious TEAE'; n = fl_ser;
  if n = 0 then value = '0';
  else value = strip(put(n, 3.)) || ' (' ||
               strip(put(n / bign * 100, 5.1)) || '%)';
  output;
  keep ord label tsh value;
run;

/* 风险差列: 高剂量 - 安慰剂 (SAS 输出安慰剂 - 高剂量, 取负) */
data rd_diff;
  set rd_teae(where=(Control = '1') in=t)
      rd_ser(where=(Control = '1') in=s);
  length label $20 tsh $8 value $20;
  tsh = 'RD';
  if t then do; ord = 1; label = 'Any TEAE';         end;
  else do;      ord = 2; label = 'Any serious TEAE'; end;
  value = strip(put(-Risk * 100, 5.1)) || ' (' ||
          strip(put(-UpperCL * 100, 5.1)) || ' - ' ||
          strip(put(-LowerCL * 100, 5.1)) || ')';
  keep ord label tsh value;
run;

data rd_all;
  set rd_counts rd_diff;
run;

proc sort data=rd_all; by ord label tsh; run;

proc transpose data=rd_all out=rd_w(drop=_name_);
  by ord label;
  id tsh;
  var value;
run;

options ps=60 ls=200;
proc report data=rd_w nowd headline split='|';
  column ord label PLACEBO XAN_HIGH XAN_LOW RD;
  define ord      / order noprint;
  define label    / display ' ' width=20;
  define PLACEBO  / display "Placebo|(N=&n1)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&n2)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&n3)";
  define RD       / display "Risk Difference (%) (95% CI)|(N=&nrd)";
run;
