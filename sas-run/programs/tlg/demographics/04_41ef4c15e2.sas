proc means data=adam.adsl(where=(saffl='Y')) nway noprint;
  class arm;
  var age;
  output out=age_s n=n mean=mean std=sd median=median
         q1=q1 q3=q3 min=min max=max;
run;

/* PUT 控制小数位；每个统计量一行，再用 TRANSPOSE 展开成各治疗组一列 */
data age_fmt;
  set age_s;
  length armshort $8 stat $10 value $30;
  armshort = ifc(arm = 'Placebo', 'PLACEBO',
              ifc(arm = 'Xanomeline High Dose', 'XAN_HIGH', 'XAN_LOW'));
  ord = 1; stat = 'n';
  value = strip(put(n, 3.));                                    output;
  ord = 2; stat = 'Mean (SD)';       /* Mean 保留 2 位、SD 保留 3 位 */
  value = strip(put(mean, 6.2)) || ' (' || strip(put(sd, 6.3)) || ')'; output;
  ord = 3; stat = 'Median';
  value = strip(put(median, 5.1));                              output;
  ord = 4; stat = 'Q1 - Q3';
  value = strip(put(q1, 5.1)) || ' - ' || strip(put(q3, 5.1));  output;
  ord = 5; stat = 'Min - Max';
  value = strip(put(min, 5.1)) || ' - ' || strip(put(max, 5.1)); output;
  keep ord stat value armshort;
run;

proc sort data=age_fmt; by ord armshort; run;

proc transpose data=age_fmt out=age_txt(drop=_name_);
  by ord stat;
  id armshort;
  var value;
run;

proc report data=age_txt nowd headline split='|';
  column ord stat PLACEBO XAN_HIGH XAN_LOW;
  define ord      / order noprint;
  define stat     / display ' ';
  define PLACEBO  / display 'Placebo|(N=86)';
  define XAN_HIGH / display 'Xanomeline High Dose|(N=84)';
  define XAN_LOW  / display 'Xanomeline Low Dose|(N=84)';
run;
