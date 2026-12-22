/* 在 LOG 中记录环境信息 */
%put NOTE: SAS &sysvlong on &sysscpl;
%put NOTE: Run at &sysdate9 &systime;

/* 关键环境信息做成小表 (对应 R 端的包版本表) */
data sesinfo;
  length item $24 value $80;
  item = 'SAS version'; value = "&sysvlong";           output;
  item = 'Platform';    value = "&sysscpl";            output;
  item = 'Run at';      value = "&sysdate9 &systime";  output;
run;

proc print data=sesinfo noobs;
  var item value;
run;
