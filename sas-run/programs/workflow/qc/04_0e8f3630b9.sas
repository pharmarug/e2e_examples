/* 日志写文件 (PROC PRINTTO LOG= 相当于 logger 的 appender_file)；
   NOSOURCE / NOSTIMER 让日志只保留消息行，不夹带源码回显和计时 NOTE */
options nosource nostimer;
proc printto log="&outdir./adsl.log" new; run;

%put NOTE: [%sysfunc(datetime(), e8601dt.)] Starting ADSL development;
proc sql noprint;
  select count(*) into :ndm     trimmed from sdtm.dm;
  select count(*) into :nadsl   trimmed from adam.adsl;
  select count(*) into :nsaf    trimmed from adam.adsl where saffl = 'Y';
  select count(*) into :ntrtsdt trimmed from adam.adsl where missing(trtsdt);
quit;
%put NOTE: Input: DM(&ndm obs);
%put NOTE: ADSL created: &nadsl subjects;
%put NOTE: Safety: &nsaf;
/* 本机 SAS 对开放代码里的单语句 %then 会报 "Expected %DO",
   所以统一用 %do/%end 块写法 */
%if &ntrtsdt > 0 %then %do;
  %put WARNING: &ntrtsdt subjects without TRTSDT;
%end;

proc printto; run;
options source stimer;

/* 回显日志内容 (对应 R 的 appender_stdout 把日志打到屏幕) */
data _null_;
  infile "&outdir./adsl.log" lrecl=300;
  input;
  file print;
  put _infile_;
run;
