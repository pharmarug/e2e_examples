/* 逐变量统计缺失数：字符缺失 = 空格，数值缺失 = . */
data dm_miss(keep=var n_miss pos);
  set sdtm.dm end=_eof;
  array c _character_;
  array n _numeric_;
  array mc[50] _temporary_;
  array mn[50] _temporary_;
  do i = 1 to dim(c);
    if c{i} = '' then mc{i} + 1;
  end;
  do i = 1 to dim(n);
    if n{i} = . then mn{i} + 1;
  end;
  if _eof then do;
    do i = 1 to dim(c);
      var = vname(c{i}); n_miss = mc{i}; pos = i; output;
    end;
    do i = 1 to dim(n);
      var = vname(n{i}); n_miss = mn{i}; pos = dim(c) + i; output;
    end;
  end;
run;

proc sort data=dm_miss; by descending n_miss pos; run;

proc print data=dm_miss noobs;
  var var n_miss;
  where n_miss > 0;
run;
