%macro dtc2dt(dtc);  /* 部分日期插补到第一天 */
  input(case length(&dtc)
          when 4 then cats(&dtc, '-01-01')
          when 7 then cats(&dtc, '-01')
          else substr(&dtc, 1, 10) end, yymmdd10.)
%mend dtc2dt;

proc sql;
  create table alive as
    select usubjid, %dtc2dt(aestdtc) as adt from sdtm.ae
      where not missing(aestdtc)
    union all
    select usubjid, %dtc2dt(aeendtc) from sdtm.ae
      where not missing(aeendtc)
    union all
    select usubjid, %dtc2dt(lbdtc) from sdtm.lb
      where not missing(lbdtc)
    union all
    select usubjid, trtedt from adsl_dth
      where not missing(trtedt);

  create table adsl as
    select a.*, b.lstalvdt format=date9.
    from adsl_dth as a left join
         (select usubjid, max(adt) as lstalvdt
          from alive group by usubjid) as b
    on a.usubjid = b.usubjid;
quit;

proc print data=adsl(obs=6) noobs;
  var usubjid trtedt dthdt lstalvdt;
run;
