/*---- 0. 人群与列总数 (Big N) ----*/
data adsl;
  set adam.adsl;
  where saffl = 'Y';
  length armshort $8;
  armshort = ifc(arm = 'Placebo', 'PLACEBO',
              ifc(arm = 'Xanomeline High Dose', 'XAN_HIGH',
              ifc(arm = 'Xanomeline Low Dose', 'XAN_LOW', 'OTHER')));
  output;
  trt01an = 99; arm = 'Total'; armshort = 'TOTAL'; output;   /* 合计列 */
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
  length stat $40 value $30 armshort $8;
  armshort = ifc(arm = 'Placebo', 'PLACEBO',
              ifc(arm = 'Xanomeline High Dose', 'XAN_HIGH',
              ifc(arm = 'Xanomeline Low Dose', 'XAN_LOW', 'TOTAL')));
  ord = 1;
  stat = 'n';         value = put(n, 3.);              sub=1; output;
  stat = 'Mean (SD)'; value = strip(put(mean, 5.1)) || ' ('
                        || strip(put(sd, 6.2)) || ')'; sub=2; output;
  stat = 'Median';    value = strip(put(median, 5.1));  sub=3; output;
  stat = 'Min, Max';  value = strip(put(min, 3.)) || ', '
                        || strip(put(max, 3.));        sub=4; output;
run;

/*---- 2. 分类变量: SEX / AGEGR1 / RACE ----*/
%macro freq(var=, ord=);
  proc freq data=adsl noprint;
    tables arm*&var / out=f_&var(drop=percent);
  run;
  proc sql;
    create table c_&var as
    select case when a.arm = 'Placebo' then 'PLACEBO'
                when a.arm = 'Xanomeline High Dose' then 'XAN_HIGH'
                when a.arm = 'Xanomeline Low Dose'  then 'XAN_LOW'
                else 'TOTAL' end as armshort,
           a.&var as stat length=40,
           case when a.count = 0 then '0'
                else put(a.count, 3.) || ' (' ||
                     strip(put(a.count / b.bign * 100, 5.1)) || '%)'
           end as value length=30,
           &ord as ord
    from f_&var a left join bign b on a.arm = b.arm;
  quit;
%mend freq;
%freq(var=agegr1, ord=2);
data c_agegr1;          /* 行序与 R 一致：>64 在前 */
  set c_agegr1;
  if stat = '>64' then sub = 1; else sub = 2;
run;
%freq(var=sex,    ord=3);
data c_sex;  set c_sex;  sub = 1; run;
%freq(var=race,   ord=4);
data c_race; set c_race; sub = 1; run;

/* 每节的小标题行（各列留空） */
data heads;
  length stat $40 value $30 armshort $8;
  value = '';
  do ord = 1 to 4;
    if      ord = 1 then stat = 'Age (years)';
    else if ord = 2 then stat = 'Age Group';
    else if ord = 3 then stat = 'Sex';
    else                 stat = 'Race';
    sub = 0;
    do armshort = 'PLACEBO', 'XAN_HIGH', 'XAN_LOW', 'TOTAL';
      output;
    end;
  end;
run;

/*---- 3. 拼接 + 转置 ----*/
data all;
  set heads age_c c_agegr1 c_sex c_race;
run;
proc sort data=all; by ord sub stat; run;
proc transpose data=all out=final(drop=_name_);
  by ord sub stat;
  id armshort;
  var value;
run;

/* proc freq 不输出 0 计数，缺失单元格即该组 0 例（标题行除外） */
data final;
  set final;
  array v PLACEBO XAN_HIGH XAN_LOW TOTAL;
  if sub ne 0 then do i = 1 to dim(v);
    if missing(v{i}) then v{i} = '0';
  end;
  drop i;
run;

/*---- 4. 输出 ----*/
options ls=132 ps=60;
title1 'Table 14.1.1';
title2 'Summary of Demographics';
footnote1 'Source: ADSL; Safety Population';
proc report data=final nowd headline split='|';
  column ord stat PLACEBO XAN_HIGH XAN_LOW TOTAL;
  define ord      / order noprint;
  define stat     / display ' '                          width=32;
  define PLACEBO  / display 'Placebo|(N=86)' width=20;
  define XAN_HIGH / display 'Xanomeline High Dose|(N=84)' width=20;
  define XAN_LOW  / display 'Xanomeline Low Dose|(N=84)' width=20;
  define TOTAL    / display 'Total|(N=254)' width=20;
  compute before ord;
    line ' ';
  endcomp;
run;
title; footnote;
