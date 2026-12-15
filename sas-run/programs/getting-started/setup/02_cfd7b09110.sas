/* 只保留数据结构 (Attributes) 与变量清单；ENGINEHOST 表里有本机路径，省略 */
ods select Attributes Position;
proc contents data=sdtm.dm varnum;
run;
ods select all;

/* 只要行列数 */
proc sql;
  select count(*) as nobs from sdtm.dm;
quit;
