libname xptout xport "%sysfunc(pathname(work))/dm.xpt";

data xptout.dm(label='Demographics');
  set sdtm.dm(keep=studyid usubjid age sex race arm);
run;

libname xptin xport "%sysfunc(pathname(work))/dm.xpt";
proc contents data=xptin.dm varnum;
run;
