/* 对应上面 R 块: 取 OS 记录 (本页 adam 库把 tern 合成数据放在最前) */
data adtte_os;
  set adam.adtte;
  where paramcd = 'OS';
run;

proc lifetest data=adtte_os method=km plots=none;
  time aval * cnsr(1);
  strata arm;
run;
