data adtte_os;
  set adam.adsl(where=(saffl = 'Y'));
  length paramcd $8 param $40 evntdesc $40 srcdom $8 srcvar $8;
  paramcd = 'OS';
  param   = 'Overall Survival (Days)';
  startdt = trtsdt;

  if dthfl = 'Y' and not missing(dthdt) then do;
    adt      = dthdt;
    cnsr     = 0;
    evntdesc = 'DEATH';
    srcdom   = 'ADSL';
    srcvar   = 'DTHDT';
  end;
  else do;
    adt      = lstalvdt;
    cnsr     = 1;
    evntdesc = 'LAST KNOWN ALIVE';
    srcdom   = 'ADSL';
    srcvar   = 'LSTALVDT';
  end;

  if nmiss(adt, startdt) = 0 and adt < startdt then adt = startdt;

  if nmiss(adt, startdt) = 0 then aval = adt - startdt + 1;
  format startdt adt date9.;
  keep studyid usubjid paramcd param startdt adt aval cnsr
       evntdesc srcdom srcvar;
run;

proc freq data=adtte_os;
  tables paramcd*cnsr*evntdesc / list missing nocum nopercent;
run;
