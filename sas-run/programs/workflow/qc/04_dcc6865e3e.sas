proc printto log="&outdir./adsl.log" new; run;

%put NOTE: [%sysfunc(datetime(), e8601dt.)] Starting ADSL;
proc sql noprint;
  select count(*) into :ndm     trimmed from sdtm.dm;
  select count(*) into :nadsl   trimmed from adam.adsl;
  select count(*) into :nsaf    trimmed from adam.adsl where saffl = 'Y';
  select count(*) into :ntrtsdt trimmed from adam.adsl where missing(trtsdt);
quit;
%put NOTE: Input: DM(&ndm obs);
%put NOTE: ADSL created: &nadsl subjects;
%put NOTE: Safety: &nsaf;
%if &ntrtsdt > 0 %then %put WARNING: &ntrtsdt subjects without TRTSDT;

proc printto; run;

/* 回显日志内容 (对应 R 的 appender_stdout 把日志打到屏幕) */
data _null_;
  infile "&outdir./adsl.log" lrecl=300;
  input;
  put _infile_;
run;
