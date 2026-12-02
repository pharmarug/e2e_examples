data dm2;
  set sdtm.dm;
  label agegr1 = 'Pooled Age Group 1';
  agegr1 = ifc(age < 65, '<65', '>=65');
run;
