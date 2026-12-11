/* SUPPDM：按受试者合并 */
proc sort data=sdtm.suppdm out=suppdm; by usubjid; run;
proc transpose data=suppdm out=suppdm_t(drop=_name_ _label_);
  by usubjid;
  id qnam;
  idlabel qlabel;
  var qval;
run;

data dm_full;
  merge sdtm.dm(in=a) suppdm_t;
  by usubjid;
  if a;
run;

proc print data=dm_full(obs=6) noobs;
  var usubjid arm itt safety efficacy complt24;
run;
