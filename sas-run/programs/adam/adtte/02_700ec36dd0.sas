/* 事件：每个受试者最早的 TEAE */
proc sort data=adam.adae(where=(trtemfl = 'Y' and
                                not missing(astdt)))
          out=teae;
  by usubjid astdt aeseq;
run;

data first_teae(keep=usubjid evtdt srcseq);
  set teae;
  by usubjid astdt aeseq;
  if first.usubjid;
  evtdt  = astdt;
  srcseq = aeseq;
run;

/* 合并到安全性人群，选择事件 / 删失 */
data adtte_ttae;
  merge adam.adsl(in=a where=(saffl = 'Y')) first_teae(in=e);
  by usubjid;
  if a;
  length paramcd $8 param $40 evntdesc $40 srcdom $8 srcvar $8;
  paramcd = 'TTAE';
  param   = 'Time to First TEAE (Days)';
  startdt = trtsdt;
  tewindt = min(trtedt + 30, eosdt);

  if e then do;
    adt = evtdt; cnsr = 0; evntdesc = 'FIRST TEAE';
    srcdom = 'ADAE'; srcvar = 'ASTDT';
  end;
  else do;
    adt = tewindt; cnsr = 1; evntdesc = 'END OF TEAE WINDOW';
    srcdom = 'ADSL'; srcvar = 'TRTEDT'; srcseq = .;
  end;
  format startdt adt date9.;
run;
