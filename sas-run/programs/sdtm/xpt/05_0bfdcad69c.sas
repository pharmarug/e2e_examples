libname xptout xport "data/adam/adsl.xpt";

data xptout.adsl(label='Subject-Level Analysis Dataset');
  retain studyid usubjid subjid siteid arm trt01p trt01a
         age agegr1 sex race trtsdt;
  attrib
    studyid length=$12 label='Study Identifier'
    usubjid length=$20 label='Unique Subject Identifier'
    subjid  length=$8  label='Subject Identifier for the Study'
    siteid  length=$4  label='Study Site Identifier'
    arm     length=$40 label='Description of Planned Arm'
    trt01p  length=$40 label='Planned Treatment for Period 01'
    trt01a  length=$40 label='Actual Treatment for Period 01'
    age     length=8   label='Age'
    agegr1  length=$10 label='Pooled Age Group 1'
    sex     length=$1  label='Sex'
    race    length=$60 label='Race'
    trtsdt  length=8   label='Date of First Exposure to Treatment'
                       format=date9.;
  set adam.adsl;
  keep studyid--trtsdt;
run;
