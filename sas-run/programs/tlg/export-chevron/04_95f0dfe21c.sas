/* %t_dm —— 标准人口学宏的迷你实现 (对应 chevron 的 dmt01)
   连续变量: n / Mean (SD) / Median / Min - Max
   分类变量: n / n (%) , 百分比按 R 端 0.5 取偶舍入 */
%macro t_dm(inds=, trtvar=, vars=, title=, outfile=);

  /* 三个治疗组 + All Patients 列 */
  %let vlist = %sysfunc(translate(%str(&vars), %str(,), %str( )));
  proc sql;
    create table _dm_all as
    select usubjid, &trtvar as trt, &vlist from &inds;
    insert into _dm_all
    select usubjid, 'All Patients', &vlist from &inds;
  quit;

  proc format;
    value $tshf
      'Placebo'              = 'PLACEBO'
      'Xanomeline High Dose' = 'XAN_HIGH'
      'Xanomeline Low Dose'  = 'XAN_LOW'
      'All Patients'         = 'TOTAL'
      other                  = 'OTHER';
  run;

  /* 类别顺序: SEX / AGEGR1 用显式顺序, 其余按字母 */
  proc format;
    value $catord
      'Male' = 1 'Female' = 2
      '>64'  = 1 '18-64'  = 2
      other  = 99;
  run;

  %local i v vn dsid ty vl vlab;
  %do i = 1 %to %sysfunc(countw(&vars));
    %let v = %scan(&vars, &i);
    %let dsid = %sysfunc(open(&inds));
    %let vn   = %sysfunc(varnum(&dsid, &v));
    %let ty   = %sysfunc(vartype(&dsid, &vn));
    %let vl   = %sysfunc(varlabel(&dsid, &vn));
    %let dsid = %sysfunc(close(&dsid));
    %if %length(&vl) > 1 %then %let vlab = &vl;
    %else %let vlab = %upcase(&v);

    %if &ty = N %then %do;
      proc means data=_dm_all nway noprint;
        class trt;
        var &v;
        output out=_m_&i n=n mean=mean std=sd median=med min=mn max=mx;
      run;
      data _r_&i;
        set _m_&i;
        length label $60 tsh $12 value $30;
        tsh = put(trt, $tshf.);
        label = "  &vlab"; ord = &i; sub = 0; value = ''; output;
        label = '    n'; ord = &i; sub = 1;
        value = strip(put(n, 3.)); output;
        label = '    Mean (SD)'; ord = &i; sub = 2;
        value = strip(put(mean, 5.1)) || ' (' || strip(put(sd, 5.1)) || ')'; output;
        label = '    Median'; ord = &i; sub = 3;
        value = strip(put(med, 5.1)); output;
        label = '    Min - Max'; ord = &i; sub = 4;
        value = strip(put(mn, 3.)) || ' - ' || strip(put(mx, 3.)); output;
        keep label tsh value ord sub;
      run;
    %end;
    %else %do;
      proc freq data=_dm_all noprint;
        tables trt*&v / out=_f_&i;
      run;
      data _f_&i;
        set _f_&i(rename=(count=cnt percent=pct));
      run;
      proc sql;
        create table _n_&i as
        select trt, sum(cnt) as n
        from _f_&i group by trt;

        create table _c_&i as
        select &v as cat,
               min(input(put(&v, $catord.), 8.)) as corder
        from _dm_all group by &v;
      quit;
      proc sort data=_c_&i; by corder cat; run;
      data _c_&i;
        set _c_&i;
        rank = _n_;
      run;

      proc sql;
        /* 完整 组×类别 网格, 保证零计数显示为 0 (与 R 一致) */
        create table _j_&i as
        select t.trt, c.cat, c.rank, n.n,
               coalesce(f.cnt, 0) as cnt
        from (select distinct trt from _dm_all) t
             cross join _c_&i c
             left join _n_&i n on t.trt = n.trt
             left join _f_&i f on t.trt = f.trt and f.&v = c.cat;
      quit;
      proc sort data=_j_&i; by trt rank; run;

      data _r_&i;
        set _j_&i;
        by trt;
        length label $60 tsh $12 value $30;
        tsh = put(trt, $tshf.);
        if first.trt then do;
          label = "  &vlab"; ord = &i; sub = 0; value = ''; output;
          label = '    n'; ord = &i; sub = 1;
          value = strip(put(n, 3.)); output;
        end;
        label = '    ' || trim(cat); ord = &i; sub = 2 + rank;
        if cnt = 0 then value = '0';
        else do;
          x  = cnt / n * 100 * 10;
          rx = round(x);
          if abs(x - int(x) - 0.5) < 1e-9 and mod(int(x), 2) = 0
            then rx = int(x);
          value = strip(put(cnt, 3.)) || ' ('
               || strip(put(rx / 10, 5.1)) || '%)';
        end;
        output;
        keep label tsh value ord sub;
      run;
    %end;
  %end;

  data _dm_rows;
    set %do i = 1 %to %sysfunc(countw(&vars)); _r_&i %end;;
  run;

  proc sort data=_dm_rows; by ord sub tsh; run;
  proc transpose data=_dm_rows out=_dm_w(drop=_name_);
    by ord sub label;
    id tsh;
    var value;
  run;

  proc sql noprint;
    select count(distinct usubjid) into :tn_p trimmed
    from &inds where &trtvar = 'Placebo';
    select count(distinct usubjid) into :tn_h trimmed
    from &inds where &trtvar = 'Xanomeline High Dose';
    select count(distinct usubjid) into :tn_l trimmed
    from &inds where &trtvar = 'Xanomeline Low Dose';
    select count(distinct usubjid) into :tn_t trimmed
    from &inds;
  quit;

  options ps=60 ls=160;
  title1 "&title";
  ods rtf file="&outfile" style=journal bodytitle;
  proc report data=_dm_w nowd headline split='|';
    column ord label PLACEBO XAN_HIGH XAN_LOW TOTAL;
    define ord      / order noprint;
    define label    / display ' ' width=40;
    define PLACEBO  / display "Placebo|(N=&tn_p)";
    define XAN_HIGH / display "Xanomeline High Dose|(N=&tn_h)";
    define XAN_LOW  / display "Xanomeline Low Dose|(N=&tn_l)";
    define TOTAL    / display "All Patients|(N=&tn_t)";
  run;
  ods rtf close;
  title;
%mend t_dm;

%t_dm(inds=adsl_std, trtvar=actarm,
      vars=aage agegr1 sex race,
      title=%str(Table 14.1.1 Demographics),
      outfile=&outdir./t_dm.rtf);
