proc sgplot data=adam.adlb;
  where saffl = 'Y' and paramcd = 'ALT' and missing(dtype)
        and avisit in ('Baseline' 'Week 2' 'Week 4' 'Week 8'
                       'Week 12' 'Week 24');
  vbox aval / category=avisit group=trt01a
              groupdisplay=cluster;
  xaxis label='Visit' discreteorder=data;
  yaxis label='ALT (U/L)';
run;
