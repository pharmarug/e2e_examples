/* 每个受试者：严重程度降序，开始日期升序，取 FIRST. */
proc sort data=adae5(where=(trtemfl='Y')) out=te;
  by usubjid descending asevn astdt aeseq;
run;

data aocc(keep=usubjid aeseq aoccifl);
  set te;
  by usubjid descending asevn astdt aeseq;
  if first.usubjid then do;
    aoccifl = 'Y';
    output;
  end;
run;

/* 每个受试者 x SOC x PT */
proc sort data=te;
  by usubjid aebodsys aedecod descending asevn astdt aeseq;
run;

data aoccp(keep=usubjid aeseq aoccpifl);
  set te;
  by usubjid aebodsys aedecod descending asevn astdt aeseq;
  if first.aedecod then do;
    aoccpifl = 'Y';
    output;
  end;
run;

proc sql;
  create table adae as
  select a.*, b.aoccifl, c.aoccpifl
  from adae5 a
       left join aocc  b on a.usubjid = b.usubjid
                        and a.aeseq = b.aeseq
       left join aoccp c on a.usubjid = c.usubjid
                        and a.aeseq = c.aeseq
  order by usubjid, aeseq;
quit;

/* 按与 R 侧 flag 推导相同的排序展示，便于逐行比对 */
proc sort data=adae;
  by usubjid aebodsys aedecod descending asevn astdt aeseq;
run;

proc print data=adae noobs;
  where usubjid = '01-701-1015';
  var usubjid aedecod astdt asev trtemfl aoccifl aoccpifl;
run;
