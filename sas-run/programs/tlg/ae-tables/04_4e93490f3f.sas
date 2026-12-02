/* 每个 AE 类别: 受试者级 0/1 指标, 再做两组比例差 */
proc freq data=subj_fl;
  where trt01a in ('Xanomeline High Dose' 'Placebo');
  tables trt01a * fl_teae
         / riskdiff(cl=wald column=2) nopercent nocol;
  ods output RiskDiffCol2 = rd_teae;
run;
