/* 由规格书生成 ATTRIB 语句，实现「排序 + 标签 + 长度」 */
data _null_;
  set spec_adsl end=eof;
  if _n_ = 1 then call execute('data adam.adsl; attrib');
  call execute(catx(' ', variable,
       cats('length=', ifc(type = 'text', '$', ''), length),
       cats("label='", label, "'")));
  if eof then call execute('; set adsl; run;');
run;

/* 检查多余 / 缺失变量 */
proc contents data=adam.adsl out=cont(keep=name) noprint; run;

proc sql;
  title "Variables in data but not in spec";
  select upcase(name) from cont
  except select upcase(variable) from spec_adsl;
  title "Variables in spec but not in data";
  select upcase(variable) from spec_adsl
  except select upcase(name) from cont;
quit;
