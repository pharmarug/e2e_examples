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
