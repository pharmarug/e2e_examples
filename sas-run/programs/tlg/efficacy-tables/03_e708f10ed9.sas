data adtte_os;
  set adam.adtte;
  where paramcd = 'OS';
run;

/*---- KM 估计、Log-rank、90 天生存率 ----*/
ods output CensoredSummary = cens      /* 事件/删失数 */
           Quartiles       = quart     /* 中位数 + 95% CI */
           HomTests        = logrank   /* Log-rank p 值 */
           ProductLimitEstimates = km;
proc lifetest data=adtte_os method=km
              conftype=loglog timelist=90 reduceout;
  time aval * cnsr(1);
  strata arm / test=logrank;
run;

/*---- Cox 比例风险模型: HR + 95% CI (vs Placebo) ----*/
ods output HazardRatios = hr;
proc phreg data=adtte_os;
  class arm(ref='Placebo') / param=ref;
  model aval * cnsr(1) = arm / ties=efron rl;
  hazardratio arm / diff=ref;
run;

/*---- 两两 Log-rank (每个剂量组 vs Placebo) ----*/
%macro lr(trt=);
  ods output HomTests = lr_&trt;
  proc lifetest data=adtte_os(where=(arm in
                ('Placebo' "&trt")));
    time aval * cnsr(1);
    strata arm / test=logrank;
  run;
%mend lr;
%lr(trt=Xanomeline Low Dose);
%lr(trt=Xanomeline High Dose);

/* ...把 cens/quart/hr/lr_* 合并、格式化、转置,
      PROC REPORT 输出 Table 14.2.5... */
