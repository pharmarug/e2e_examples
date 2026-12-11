data teae;
  set adam.adae;
  where saffl = 'Y' and trtemfl = 'Y';
run;

/* 三个治疗组 + Total 列: 每条记录复制一份归入 TOTAL */
data teae_all;
  set teae;
  length trtcol $8;
  if trt01a = 'Placebo' then trtcol = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then trtcol = 'XAN_HIGH';
  else trtcol = 'XAN_LOW';
  output;
  trtcol = 'TOTAL';
  output;
run;

/* 分母: ADSL 各治疗组 + Total */
data adsl_s;
  set adam.adsl;
  where saffl = 'Y';
  length trtcol $8;
  if trt01a = 'Placebo' then trtcol = 'PLACEBO';
  else if trt01a = 'Xanomeline High Dose' then trtcol = 'XAN_HIGH';
  else if trt01a = 'Xanomeline Low Dose' then trtcol = 'XAN_LOW';
  else return;
  output;
  trtcol = 'TOTAL';
  output;
run;

proc sql noprint;
  create table bign4 as
  select trtcol, count(distinct usubjid) as bign
  from adsl_s group by trtcol;

  /* 总体: 至少一次 TEAE 的受试者数 */
  create table top_cnt as
  select trtcol, count(distinct usubjid) as n
  from teae_all group by trtcol;

  /* SOC 层: 受试者数 + 事件数 */
  create table soc_cnt as
  select trtcol, aebodsys,
         count(distinct usubjid) as nsubj,
         count(*)                as nevt
  from teae_all group by trtcol, aebodsys;

  /* PT 层: 受试者数 */
  create table pt_cnt as
  select trtcol, aebodsys, aedecod,
         count(distinct usubjid) as n
  from teae_all group by trtcol, aebodsys, aedecod;

  /* 只保留任一组发生率 >= 5% 的 PT (不含 Total 列) */
  create table pt_keep as
  select p.aebodsys, p.aedecod
  from pt_cnt p join bign4 b on p.trtcol = b.trtcol
  where p.trtcol ne 'TOTAL'
  group by p.aebodsys, p.aedecod
  having max(p.n / b.bign) >= 0.05;

  /* 至少保留一个 PT 的 SOC (同 R: 无 PT 的 SOC 整段剔除) */
  create table soc_keep as
  select distinct aebodsys from pt_keep;

  /* 排序分数: 各列受试者数之和 (降序) */
  create table soc_score as
  select aebodsys, sum(nsubj) as score
  from soc_cnt
  where aebodsys in (select aebodsys from soc_keep)
  group by aebodsys;
  create table pt_score as
  select aebodsys, aedecod, sum(n) as score
  from pt_cnt group by aebodsys, aedecod;
quit;

/* SOC 排序 / PT 排序 (同 R 的 cont_n_allcols / score_occurrences) */
proc sort data=soc_score; by descending score aebodsys; run;
data soc_rank;
  set soc_score;
  ord = _n_;
run;

proc sort data=pt_score; by aebodsys descending score aedecod; run;
proc sort data=soc_rank; by aebodsys; run;
data pt_rank;
  merge pt_score soc_rank(keep=aebodsys ord);
  by aebodsys;
  if first.aebodsys then pto = 0;
  pto + 1;
run;
proc sort data=pt_rank; by aebodsys aedecod; run;

/* 总体汇总行 */
proc sort data=top_cnt; by trtcol; run;
proc sort data=bign4;   by trtcol; run;
data rep_top;
  merge top_cnt bign4;
  by trtcol;
  length label $60 value $20;
  ord = 0; sub = 0; pto = 0;
  label = 'Total number of subjects with at least one TEAE';
  value = strip(put(n, 3.)) || ' (' || strip(put(n / bign * 100, 5.1)) || '%)';
  keep ord sub pto label trtcol value;
run;

/* SOC 标题行 + SOC 汇总行 */
proc sql;
  create table soc_pct as
  select s.trtcol, s.aebodsys, s.nsubj, s.nevt,
         b.bign, s.nsubj / b.bign * 100 as pct
  from soc_cnt s join bign4 b on s.trtcol = b.trtcol
  where s.aebodsys in (select aebodsys from soc_keep)
  order by s.aebodsys, s.trtcol;
quit;

data rep_soc_hdr;
  set soc_rank;
  length label $60 value $20;
  sub = 0; pto = 0;
  label = aebodsys;
  value = '';
  do trtcol = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW', 'TOTAL';
    output;
  end;
  keep ord sub pto label trtcol value;
run;

data rep_soc_u rep_soc_e;
  merge soc_pct(in=a) soc_rank(keep=aebodsys ord);
  by aebodsys;
  if a;
  length label $60 value $20;
  sub = 1; pto = 0;
  label = '  Total number of subjects with at least one TEAE';
  value = strip(put(nsubj, 3.)) || ' (' || strip(put(pct, 5.1)) || '%)';
  output rep_soc_u;
  sub = 2;
  label = '  Total number of TEAEs';
  value = strip(put(nevt, 3.));
  output rep_soc_e;
run;

/* PT 行 */
proc sql;
  create table pt_rows as
  select p.trtcol, p.aebodsys, p.aedecod, p.n, b.bign,
         p.n / b.bign * 100 as pct
  from pt_cnt p
       join bign4   b on p.trtcol = b.trtcol
       join pt_keep k on p.aebodsys = k.aebodsys and p.aedecod = k.aedecod
  order by p.aebodsys, p.aedecod, p.trtcol;
quit;

data rep_pt;
  merge pt_rows(in=a) pt_rank;
  by aebodsys aedecod;
  if a;
  length label $60 value $20;
  sub = 3;
  label = '  ' || aedecod;
  if n = 0 then value = '0';
  else do;
    /* R 的百分比按 0.5 取偶舍入 (6.25 -> 6.2); SAS PUT 为四舍五入, 单独修正 */
    x  = pct * 10;
    rx = round(x);
    if abs(x - int(x) - 0.5) < 1e-9 and mod(int(x), 2) = 0 then rx = int(x);
    value = strip(put(n, 3.)) || ' (' || strip(put(rx / 10, 5.1)) || '%)';
  end;
  keep ord sub pto label trtcol value;
run;

/* 拼接、转置 TRT 为列 */
data final_soc;
  set rep_top rep_soc_hdr rep_soc_u rep_soc_e rep_pt;
run;

proc sort data=final_soc; by ord sub pto label trtcol; run;

proc transpose data=final_soc out=soc_w(drop=_name_);
  by ord sub pto label;
  id trtcol;
  var value;
run;

/* 列标题用 ADSL 大 N */
proc sql noprint;
  select bign into :npl trimmed from bign4 where trtcol = 'PLACEBO';
  select bign into :nxh trimmed from bign4 where trtcol = 'XAN_HIGH';
  select bign into :nxl trimmed from bign4 where trtcol = 'XAN_LOW';
  select bign into :ntt trimmed from bign4 where trtcol = 'TOTAL';
quit;

options ps=60 ls=200;
title1 'Table 14.3.2';
title2 'TEAEs by System Organ Class and Preferred Term';
title3 '(Preferred Terms with incidence >= 5% in any group)';
footnote1 'Source: ADAE; Safety Population';
proc report data=soc_w nowd headline split='|';
  column ord sub pto label PLACEBO XAN_HIGH XAN_LOW TOTAL;
  define ord      / order noprint;
  define sub      / order noprint;
  define pto      / order noprint;
  define label    / display 'System Organ Class|  Dictionary-Derived Term'
                    width=55;
  define PLACEBO  / display "Placebo|(N=&npl)";
  define XAN_HIGH / display "Xanomeline High Dose|(N=&nxh)";
  define XAN_LOW  / display "Xanomeline Low Dose|(N=&nxl)";
  define TOTAL    / display "Total|(N=&ntt)";
run;
title; footnote;
