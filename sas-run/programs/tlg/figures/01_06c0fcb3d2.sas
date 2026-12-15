/* 对应上面 R 块: 取 OS 记录 (本页 adam 库把 tern 合成数据放在最前) */
data adtte_os;
  set adam.adtte;
  where paramcd = 'OS';
run;

/* 只保留与 R 的 survfit() / survdiff() 对应的表:
   中位生存时间 (Quartiles)、删失汇总 (CensoredSummary)、log-rank 检验 (HomTests) */
ods select Quartiles CensoredSummary HomTests;
proc lifetest data=adtte_os method=km plots=none;
  time aval * cnsr(1);
  strata arm;
run;
ods select all;
