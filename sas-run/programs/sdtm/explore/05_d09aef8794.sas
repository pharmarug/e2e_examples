%macro chk_subj(dom);
  proc sql;
    create table orphan_&dom as
    select distinct usubjid
    from sdtm.&dom
    where usubjid not in (select usubjid from sdtm.dm);
  quit;
  %put NOTE: &dom: &sqlobs subject(s) not in DM;
%mend chk_subj;

%chk_subj(ae) %chk_subj(ex) %chk_subj(lb)
%chk_subj(vs) %chk_subj(ds) %chk_subj(mh) %chk_subj(cm)

/* 结果汇总：各域不在 DM 中的受试者数 */
proc sql;
  select 'AE' as domain, count(*) as n_orphan from orphan_ae
  union all select 'CM', count(*) from orphan_cm
  union all select 'DS', count(*) from orphan_ds
  union all select 'EX', count(*) from orphan_ex
  union all select 'LB', count(*) from orphan_lb
  union all select 'MH', count(*) from orphan_mh
  union all select 'VS', count(*) from orphan_vs
  order by domain;
quit;
