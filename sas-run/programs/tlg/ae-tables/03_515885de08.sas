data teae;
  set adam.adae;
  where saffl = 'Y' and trtemfl = 'Y';
run;

proc sql;
  /* SOC 层: 受试者数 + 事件数 */
  create table soc as
  select trt01a, aebodsys,
         count(distinct usubjid) as n,
         count(*)                as nevt
  from teae group by trt01a, aebodsys;

  /* PT 层: 受试者数 */
  create table pt as
  select trt01a, aebodsys, aedecod,
         count(distinct usubjid) as n
  from teae group by trt01a, aebodsys, aedecod;

  /* 合并分母并算百分比 */
  create table pt_pct as
  select p.*, b.bign, p.n / b.bign * 100 as pct
  from pt p inner join bign b on p.trt01a = b.trt01a;

  /* 保留任一组发生率 >= 5% 的 PT */
  create table pt_keep as
  select distinct aebodsys, aedecod
  from pt_pct group by aebodsys, aedecod
  having max(pct) >= 5;

  /* 排序变量: SOC/PT 合计受试者数 (降序) */
  create table soc_ord as
  select aebodsys, count(distinct usubjid) as soc_tot
  from teae group by aebodsys;
  create table pt_ord as
  select aebodsys, aedecod,
         count(distinct usubjid) as pt_tot
  from teae group by aebodsys, aedecod;
quit;

/* ...格式化 n (%)、转置 TRT01A 为列、合并排序变量... */
proc sort data=final;
  by descending soc_tot aebodsys
     sortord descending pt_tot aedecod;
run;

title1 'Table 14.3.2';
title2 'TEAEs by System Organ Class and Preferred Term';
proc report data=final nowd headline split='|';
  column soc_tot aebodsys sortord pt_tot label
         placebo xanomeline_high_dose xanomeline_low_dose total;
  define soc_tot  / order descending noprint;
  define aebodsys / order noprint;
  define sortord  / order noprint;
  define pt_tot   / order descending noprint;
  define label    / display
         'System Organ Class|  Preferred Term' flow width=45;
  /* ... */
  compute before aebodsys;
    line ' ';
  endcomp;
run;
