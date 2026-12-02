proc report data=adam.adsl(where=(saffl='Y'))
            nowd headline;
  column arm,age;
  define arm / across 'Treatment';
  define age / analysis mean 'Mean Age' format=8.2;
run;
