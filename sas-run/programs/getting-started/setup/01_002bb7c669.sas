/* autoexec.sas / setup.sas */
%let root = /study_abc123;
/* [sas-run] RAW 库已由运行器定义 */
/* [sas-run] SDTM 库已由运行器定义 */
/* [sas-run] ADAM 库已由运行器定义 */

options mautosource sasautos=("&root/macros" sasautos);

%put &root/data/sdtm;
