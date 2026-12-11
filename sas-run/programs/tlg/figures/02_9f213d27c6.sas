ods graphics on / width=9in height=6in;
options orientation=landscape;

title1 'Figure 14.2.1';
title2 'Kaplan-Meier Plot of Overall Survival';

/* 自动 KM 图 (含风险集表 / log-rank p), 同时收集绘图数据;
   NOPRINT 隐藏统计输出对象, 只留图形 */
ods output Survivalplot = km_plot;
proc lifetest data=adtte_os method=km noprint
     plots=survival(atrisk=0 to 4000 by 1000 test);
  time aval * cnsr(1);
  strata arm / test=logrank;
run;

/* 更精细的控制: 输出绘图数据再用 SGPLOT */
ods rtf file="&outdir./f_km_os.rtf";
proc sgplot data=km_plot;
  step x=time y=survival / group=stratum name='s';
  scatter x=time y=censored / group=stratum
          markerattrs=(symbol=plus);
  xaxistable atrisk / x=tatrisk class=stratum
          colorgroup=stratum location=outside;
  xaxis label='Time (Days)' values=(0 to 4000 by 1000);
  yaxis label='Overall Survival Probability'
        values=(0 to 1 by 0.25);
  keylegend 's' / location=inside position=topright;
run;
ods rtf close;
title;
