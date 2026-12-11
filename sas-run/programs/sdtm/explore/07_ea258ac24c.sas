/* SUPPAE：IDVAR = AESEQ，按记录合并 */
data suppae;
  set sdtm.suppae;
  aeseq = input(idvarval, best.);
run;
proc sort data=suppae; by usubjid aeseq; run;
proc transpose data=suppae out=suppae_t(drop=_name_ _label_);
  by usubjid aeseq;
  id qnam;
  idlabel qlabel;
  var qval;
run;

proc sort data=sdtm.ae out=ae; by usubjid aeseq; run;
data ae_full;
  merge ae(in=a) suppae_t;
  by usubjid aeseq;
  if a;
run;

proc freq data=ae_full;
  tables aetrtem / nocum nopercent;
run;

/* QLABEL 转置后成为变量标签 */
proc sql;
  select memname, name, label
  from dictionary.columns
  where libname = 'WORK' and memname = 'AE_FULL' and name = 'AETRTEM';
quit;
