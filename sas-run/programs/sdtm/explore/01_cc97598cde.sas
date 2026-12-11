/* 每个域的受试者数（R 侧 nsubj 列） */
proc sql;
  create table subj_cnt as
  select 'DM' as memname, 1 as ord, count(distinct usubjid) as nsubj from sdtm.dm
  union all select 'AE', 2, count(distinct usubjid) from sdtm.ae
  union all select 'EX', 3, count(distinct usubjid) from sdtm.ex
  union all select 'LB', 4, count(distinct usubjid) from sdtm.lb
  union all select 'VS', 5, count(distinct usubjid) from sdtm.vs
  union all select 'DS', 6, count(distinct usubjid) from sdtm.ds
  union all select 'MH', 7, count(distinct usubjid) from sdtm.mh
  union all select 'CM', 8, count(distinct usubjid) from sdtm.cm
  order by ord;
quit;

/* 行数 / 变量数来自数据字典，再并入受试者数 */
proc sql;
  create table domain_meta as
  select d.memname, d.nobs, d.nvar, c.nsubj
  from dictionary.tables d, subj_cnt c
  where d.libname = 'SDTM' and d.memname = c.memname
  order by c.ord;
quit;

proc print data=domain_meta noobs;
run;
