/* 保存高分辨率图片: 对应 R 的 ggsave() */
ods listing gpath="&outdir." image_dpi=300;
ods graphics on / reset imagename='f_km_os'
                  imagefmt=png width=10in height=7in;
proc sgplot data=km_plot;
  step x=time y=survival / group=stratum;
  xaxis label='Time (Days)';
  yaxis label='Overall Survival Probability';
run;

/* 第二张图存为 PDF (对应 ggsave 的 .pdf) */
options orientation=landscape;
ods pdf file="&outdir./f_alt_box.pdf";
proc sgplot data=alt;
  vbox aval / category=avisit group=trt01a
              groupdisplay=cluster;
  xaxis label='Visit' discreteorder=data;
  yaxis label='ALT (U/L)';
run;
ods pdf close;

ods graphics off;

/* 对应 R 的 file.exists() */
data chk;
  length file $20;
  file = 'f_km_os.png';
  ok   = fileexist("&outdir./f_km_os.png");
  output;
  file = 'f_alt_box.pdf';
  ok   = fileexist("&outdir./f_alt_box.pdf");
  output;
run;

proc print data=chk label noobs;
  var file ok;
  label ok = 'exists';
run;
