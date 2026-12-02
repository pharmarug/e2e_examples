data raw_ae;
  infile datalines dlm='|' dsd;
  length subject_id $7 ae_term $40 ae_start $10 ser $1;
  input subject_id ae_term ae_start sev_code ser;
  datalines;
001-001|Headache|25/01/2024|1|N
001-001|Nausea|UN/02/2024|2|N
002-001|Rash|10/02/2024|3|Y
;
run;
