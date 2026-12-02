proc sort data=adam.adtr out=spider;
  where paramcd = 'SDIAM';
  by usubjid avisitn;
run;

proc sgplot data=spider;
  series x=avisitn y=pchg / group=usubjid
         grouplc=arm groupmc=arm markers
         lineattrs=(pattern=solid);
  refline -30 20 / axis=y lineattrs=(pattern=dash);
  xaxis label='Visit' values=(0 to 4 by 1);
  yaxis label='Change from Baseline (%)';
run;
