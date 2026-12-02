proc compare base=base compare=comp
             out=diffs outbase outcomp outnoequal noprint;
  id usubjid;
  var trt01a age sex saffl;
run;

/* 只在一边出现的观测 */
data only_base only_comp;
  merge base(in=a keep=usubjid) comp(in=b keep=usubjid);
  by usubjid;
  if a and not b then output only_base;
  if b and not a then output only_comp;
run;
