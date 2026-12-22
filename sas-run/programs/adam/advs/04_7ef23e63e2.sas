/* 1) 治疗前非缺失记录，排序后取 LAST. 作为基线 */
proc sort data=advs3(where=(not missing(aval) and
                            . < adt <= trtsdt))
          out=pre;
  by usubjid paramcd atptn adt visitnum vsseq;
run;

data bl(keep=usubjid paramcd atptn vsseq ablfl base);
  set pre;
  by usubjid paramcd atptn adt visitnum vsseq;
  length ablfl $1;
  if last.atptn then do;
    ablfl = 'Y';
    base  = aval;
    output;
  end;
run;

/* 2) ABLFL 合并回基线记录本身 */
proc sort data=advs3; by usubjid paramcd atptn vsseq; run;

data advs4;
  merge advs3(in=a) bl(keep=usubjid paramcd atptn vsseq ablfl);
  by usubjid paramcd atptn vsseq;
  if a;
run;

/* 3) BASE 合并到该参数/时间点的所有记录 */
proc sort data=advs4; by usubjid paramcd atptn; run;

data advs4;
  merge advs4(in=a) bl(keep=usubjid paramcd atptn base);
  by usubjid paramcd atptn;
  if a;
run;

data advs4_sel;
  set advs4;
  where usubjid = '01-701-1015' and paramcd = 'SYSBP' and atptn = 815;
run;

proc sort data=advs4_sel; by adt vsseq; run;

proc print data=advs4_sel(obs=5) noobs;
  var usubjid paramcd atpt visit adt aval ablfl base;
run;
