/* 由规格书的编码表生成 informat */
data cntlin;
  set spec_cl(where=(codelist = 'AGEGR1N'));
  fmtname = 'AGEGR1N';
  type    = 'I';             /* informat: decode -> code */
  start   = decode;
  label   = code;
  keep fmtname type start label;
run;

proc format cntlin=cntlin; run;

data adsl;
  set adsl;
  agegr1n = input(agegr1, agegr1n.);
run;
