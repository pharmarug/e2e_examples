data sdtm_dm;
  retain studyid domain usubjid subjid siteid brthdtc age
         ageu sex race arm armcd rficdtc rfstdtc rfxstdtc
         dmdtc dmdy;
  length studyid $8 domain $2 usubjid $20 subjid $7 siteid $3
         brthdtc rficdtc rfstdtc rfxstdtc dmdtc $10
         ageu $5 sex $1 race $40 arm $40 armcd $8;
  set raw_dm;

  studyid = 'STUDY001';
  domain  = 'DM';
  usubjid = catx('-', studyid, subject_id);
  subjid  = subject_id;
  siteid  = site;
  brthdtc = birth_date;

  /* 知情同意日的周岁年龄（可重复） */
  _brth = input(birth_date, yymmdd10.);
  _icdt = input(consent_dt, yymmdd10.);
  age   = intck('year', _brth, _icdt, 'c');
  ageu  = 'YEARS';

  sex = sex_code;
  select (race_code);
    when (1) race = 'WHITE';
    when (2) race = 'BLACK OR AFRICAN AMERICAN';
    otherwise race = '';
  end;

  arm = trt_arm;
  select (trt_arm);
    when ('Drug A')  armcd = 'DRUGA';
    when ('Placebo') armcd = 'PLACEBO';
    otherwise armcd = '';
  end;

  rficdtc  = consent_dt;
  rfstdtc  = rand_dt;
  rfxstdtc = first_dose_dt;
  dmdtc    = consent_dt;

  /* 研究日：没有第 0 天 */
  _dmdt = _icdt;
  _rfst = input(rfstdtc, yymmdd10.);
  if _dmdt >= _rfst then dmdy = _dmdt - _rfst + 1;
  else dmdy = _dmdt - _rfst;

  keep studyid--dmdy;
run;
