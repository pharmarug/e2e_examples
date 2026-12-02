proc means data=adam.adsl(where=(saffl='Y')) nway noprint;
  class arm;
  var age;
  output out=stat n=n mean=mean std=sd;
run;

data stat;
  set stat;
  length c_n c_msd $20;
  c_n   = put(n, 3.);
  c_msd = put(mean, 5.1) || ' (' || strip(put(sd, 5.2)) || ')';
run;

proc report data=stat nowd;
  column arm, (c_n c_msd);
  define arm   / across;
  define c_n   / display 'n';
  define c_msd / display 'Mean (SD)';
run;
