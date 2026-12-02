options orientation=landscape nodate nonumber
        papersize=letter;

/* 1. 文本 */
ods listing file="&outdir./t_dm.txt";
proc report data=t_dm nowd; /* ... */ run;
ods listing close;

/* 2. Word / RTF */
ods rtf file="&outdir./t_dm.rtf" style=csr_rtf
        bodytitle;
proc report data=t_dm nowd; /* ... */ run;
ods rtf close;

/* 3. PDF */
ods pdf file="&outdir./t_dm.pdf" style=journal;
proc report data=t_dm nowd; /* ... */ run;
ods pdf close;

/* 4. 图形 */
ods listing gpath="&outdir." image_dpi=300;
ods graphics on / imagename='f_age' imagefmt=png
                  width=10in height=7in;
proc sgplot data=adam.adsl;
  vbox age / category=arm;
run;
