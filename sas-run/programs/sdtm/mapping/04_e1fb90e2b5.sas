proc sort data=sdtm_dm(keep=usubjid rfstdtc) out=dm_ref;
  by usubjid;
run;

data ae1;
  length studyid $8 domain $2 usubjid $20 aeterm $200
         aestdtc $10 aesev $8 aeser $1;
  set raw_ae;
  studyid = 'STUDY001';
  domain  = 'AE';
  usubjid = catx('-', studyid, subject_id);
  aeterm  = strip(ae_term);

  /* DD/MM/YYYY -> ISO 8601，未知日截断为 YYYY-MM */
  _dd = scan(ae_start, 1, '/');
  _mm = scan(ae_start, 2, '/');
  _yy = scan(ae_start, 3, '/');
  if upcase(_dd) = 'UN' then aestdtc = catx('-', _yy, _mm);
  else aestdtc = catx('-', _yy, _mm, _dd);

  select (sev_code);
    when (1) aesev = 'MILD';
    when (2) aesev = 'MODERATE';
    when (3) aesev = 'SEVERE';
    otherwise;
  end;
  aeser = ser;
run;

proc sort data=ae1; by usubjid aestdtc aeterm; run;

data sdtm_ae;
  merge ae1(in=a) dm_ref;
  by usubjid;
  if a;
  if first.usubjid then aeseq = 0;
  aeseq + 1;
  /* 只有完整日期才计算研究日 */
  if length(aestdtc) = 10 then do;
    _d = input(aestdtc, yymmdd10.) - input(rfstdtc, yymmdd10.);
    aestdy = ifn(_d >= 0, _d + 1, _d);
  end;
  keep studyid domain usubjid aeseq aeterm aesev aeser
       aestdtc aestdy;
run;

/* keep= 不改变列序，用 var 语句按 R 的 select() 顺序输出 */
proc print data=sdtm_ae(obs=6) noobs;
  var studyid domain usubjid aeseq aeterm aesev aeser aestdtc aestdy;
run;
