proc means data=adam.adsl(where=(saffl='Y')) nway noprint;
  class arm;
  var age;
  output out=stat n=n mean=mean std=sd;
run;

/* 每个统计量占一行，转置成宽表后输出（与 R 的行列布局一致） */
data stat2;
  set stat;
  length armshort $8 stat $10 value $20;
  armshort = ifc(arm = 'Placebo', 'PLACEBO',
              ifc(arm = 'Xanomeline High Dose', 'XAN_HIGH', 'XAN_LOW'));
  ord = 1; stat = 'n';
  value = strip(put(n, 3.));                                           output;
  ord = 2; stat = 'Mean (SD)';
  value = strip(put(mean, 5.1)) || ' (' || strip(put(sd, 5.2)) || ')'; output;
  keep ord stat value armshort;
run;

proc sort data=stat2; by ord armshort; run;

proc transpose data=stat2 out=statw(drop=_name_);
  by ord stat;
  id armshort;
  var value;
run;

proc report data=statw nowd headline;
  column ord stat PLACEBO XAN_HIGH XAN_LOW;
  define ord      / order noprint;
  define stat     / display ' ';
  define PLACEBO  / display 'Placebo';
  define XAN_HIGH / display 'Xanomeline High Dose';
  define XAN_LOW  / display 'Xanomeline Low Dose';
run;
