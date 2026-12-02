ods listing gpath="&outdir." image_dpi=300;
ods graphics on / reset imagename='f_km_os'
                  imagefmt=png width=10in height=7in;
/* ... PROC LIFETEST / SGPLOT ... */
ods graphics off;
