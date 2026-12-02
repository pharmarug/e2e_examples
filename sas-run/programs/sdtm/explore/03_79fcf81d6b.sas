proc format;
  value $miss ' ' = 'Missing' other = 'Present';
  value  nmiss  . = 'Missing' other = 'Present';
run;

proc freq data=sdtm.dm;
  tables _all_ / missing nocum;
  format _character_ $miss. _numeric_ nmiss.;
run;
