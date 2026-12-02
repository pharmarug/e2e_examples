proc means data=advs_f nway noprint;
  by paramn param avisitn avisit;
  class trt01an;
  var aval chg;
  output out=vs_s
         n(aval chg)=n_aval n_chg
         mean(aval chg)=m_aval m_chg
         std(aval chg)=s_aval s_chg
         median(aval chg)=md_aval md_chg
         min(aval chg)=mn_aval mn_chg
         max(aval chg)=mx_aval mx_chg;
run;

/* ...格式化为 stat × (trt, aval/chg) 结构... */
proc report data=vs_final nowd headline split='|';
  column param avisit stat
         trt01an, (c_aval c_chg);
  define param  / order 'Parameter';
  define avisit / order order=data 'Visit';
  define stat   / display ' ';
  define trt01an/ across format=trt. ' ';
  define c_aval / display 'Value|at Visit';
  define c_chg  / display 'Change from|Baseline';
run;
