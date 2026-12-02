/*---- 0. 人群与列总数 (Big N) ----*/
data adsl;
  set adam.adsl;
  where saffl = 'Y';
  output;
  trt01an = 99; arm = 'Total'; output;   /* 合计列 */
run;

proc sql noprint;
  create table bign as
  select arm, count(distinct usubjid) as bign
  from adsl group by arm;
quit;

/*---- 1. 连续变量: AGE ----*/
proc means data=adsl nway noprint;
  class arm;
  var age;
  output out=age_s n=n mean=mean std=sd
         median=median min=min max=max;
run;

data age_c;
  set age_s;
  length stat $40 value $30;
  ord = 1;
  stat = 'n';         value = put(n, 3.);             sub=1; output;
  stat = 'Mean (SD)'; value = put(mean, 5.1) || ' ('
                        || strip(put(sd, 6.2)) || ')'; sub=2; output;
  stat = 'Median';    value = put(median, 5.1);       sub=3; output;
  stat = 'Min, Max';  value = put(min, 3.) || ', '
                        || strip(put(max, 3.));       sub=4; output;
run;

/*---- 2. 分类变量: SEX / AGEGR1 / RACE ----*/
%macro freq(var=, ord=);
  proc freq data=adsl noprint;
    tables arm*&var / out=f_&var(drop=percent);
  run;
  proc sql;
    create table c_&var as
    select a.arm, a.&var as stat length=40,
           put(a.count, 3.) || ' (' ||
           strip(put(a.count / b.bign * 100, 5.1)) || '%)'
             as value length=30,
           &ord as ord
    from f_&var a left join bign b on a.arm = b.arm;
  quit;
%mend freq;
%freq(var=agegr1, ord=2);
%freq(var=sex,    ord=3);
%freq(var=race,   ord=4);

/*---- 3. 拼接 + 转置 ----*/
data all;
  set age_c c_agegr1 c_sex c_race;
run;
proc sort data=all; by ord sub stat; run;
proc transpose data=all out=final(drop=_name_);
  by ord sub stat;
  id arm;
  var value;
run;

/*---- 4. 输出 ----*/
title1 'Table 14.1.1';
title2 'Summary of Demographics';
footnote1 'Source: ADSL';
proc report data=final nowd headline split='|';
  column ord stat placebo xanomeline_low_dose
         xanomeline_high_dose total;
  define ord  / order noprint;
  define stat / display ' ';
  /* ... 每列 DEFINE，列标题里拼接 (N=xx) ... */
  compute before ord;
    line ' ';
  endcomp;
run;
