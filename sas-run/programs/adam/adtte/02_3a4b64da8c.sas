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

  /* admiral 语义：早于 STARTDT 的事件/删失日期截断到 STARTDT */
  if nmiss(adt, startdt) = 0 and adt < startdt then adt = startdt;
  format startdt adt date9.;
run;

/* R 侧 adtte 在此已包含 OS + TTAE，这里同样合并后再计数 */
data adtte2_all;
  set adtte_os adtte_ttae;
run;

proc freq data=adtte2_all;
  tables paramcd*cnsr*evntdesc / list missing nocum nopercent;
run;
