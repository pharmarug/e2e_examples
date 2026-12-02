data advs_f;
  set adam.advs;
  where saffl = 'Y' and paramcd in ('SYSBP' 'DIABP')
        and atpt = 'AFTER LYING DOWN FOR 5 MINUTES'
        and missing(dtype)
        and avisit in ('Week 12' 'Week 24')
        and not missing(chg);
run;

proc sort data=advs_f;
  by paramn param avisitn avisit;
run;

proc means data=advs_f nway noprint;
  by paramn param avisitn avisit;
  class trt01an trt01a;
  var chg;
  output out=chg_s n=n mean=mean std=sd
         median=median min=min max=max;
run;

data chg_c;
  set chg_s;
  length c1-c4 $30;
  c1 = put(n, 3.);
  c2 = put(mean, 6.1) || ' (' || strip(put(sd, 7.2)) || ')';
  c3 = put(median, 6.1);
  c4 = strip(put(min, 6.1)) || ', ' || strip(put(max, 6.1));
run;
/* ...转置 TRT01A 为列后 PROC REPORT... */
