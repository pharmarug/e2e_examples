data adsl_xpt;
  attrib
    STUDYID length=$12 label='Study Identifier'
    USUBJID length=$20 label='Unique Subject Identifier'
    SUBJID  length=$8  label='Subject Identifier for the Study'
    SITEID  length=$4  label='Study Site Identifier'
    ARM     length=$40 label='Description of Planned Arm'
    TRT01P  length=$40 label='Planned Treatment for Period 01'
    TRT01A  length=$40 label='Actual Treatment for Period 01'
    AGE     length=8   label='Age'
    AGEGR1  length=$10 label='Pooled Age Group 1'
    SEX     length=$1  label='Sex'
    RACE    length=$60 label='Race';
  set adam.adsl(keep=studyid usubjid subjid siteid arm trt01p
                     trt01a age agegr1 sex race);
run;

proc datasets lib=work nolist;
  modify adsl_xpt(label='Subject-Level Analysis Dataset');
quit;

libname xptout xport "%sysfunc(pathname(work))/adsl2.xpt";
proc copy in=work out=xptout memtype=data;
  select adsl_xpt;
run;
libname xptout clear;

/* 读回检查：数据集标签、变量标签 / 长度 */
libname xptin xport "%sysfunc(pathname(work))/adsl2.xpt";
proc contents data=xptin.adsl_xpt varnum;
run;
libname xptin clear;
