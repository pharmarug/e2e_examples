data raw_dm;
  infile datalines dlm='|' dsd;
  length subject_id $7 site $3 birth_date $10 sex_code $1
         race_code 8 consent_dt rand_dt first_dose_dt $10 trt_arm $10;
  input subject_id site birth_date sex_code race_code
        consent_dt rand_dt first_dose_dt trt_arm;
  datalines;
001-001|001|1960-05-15|F|1|2024-01-15|2024-01-22|2024-01-23|Drug A
001-002|001|1975-08-20|M|2|2024-01-20|2024-01-28|2024-01-28|Placebo
002-001|002|1968-11-03|F|1|2024-02-01|2024-02-08|2024-02-09|Drug A
;
run;
