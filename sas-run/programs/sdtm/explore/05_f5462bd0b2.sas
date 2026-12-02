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
