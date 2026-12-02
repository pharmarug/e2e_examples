/* SAS：规格书通常是 Excel，用 PROC IMPORT 读入各个 sheet */
proc import datafile="/project/specs/adam_spec.xlsx"
            out=spec_vars dbms=xlsx replace;
  sheet="Variables";
run;

proc import datafile="/project/specs/adam_spec.xlsx"
            out=spec_cl dbms=xlsx replace;
  sheet="Codelists";
run;

data spec_adsl;
  set spec_vars;
  where upcase(dataset) = 'ADSL';
run;

proc sort data=spec_adsl; by order; run;
