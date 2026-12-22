proc freq data=sdtm.dm;
  tables armcd*arm / list missing nocum nopercent;
run;

proc freq data=sdtm.ae;
  tables aeser / missing nocum nopercent;
run;
