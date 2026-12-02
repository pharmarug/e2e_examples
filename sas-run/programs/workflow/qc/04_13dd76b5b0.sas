proc printto log="&root./logs/adsl.log" new; run;

%put NOTE: [%sysfunc(datetime(), e8601dt.)] Starting ADSL;
proc sql noprint;
  select count(*) into :ndm trimmed from sdtm.dm;
quit;
%put NOTE: Input: DM(&ndm obs);
/* ... */
%put NOTE: ADSL created: &nadsl subjects;

proc printto; run;
