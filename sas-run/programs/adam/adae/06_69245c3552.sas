data adae5;
  set adae4;
  length asev $8;
  asev = aesev;
  select (aesev);
    when ('MILD')     asevn = 1;
    when ('MODERATE') asevn = 2;
    when ('SEVERE')   asevn = 3;
    otherwise         asevn = .;
  end;
run;

proc freq data=adae5;
  tables asevn*asev / list missing nocum nopercent;
run;
