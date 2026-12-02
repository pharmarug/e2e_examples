/* 在日志中记录 SAS 版本与已安装产品 */
%put NOTE: SAS version &sysvlong on &sysscpl;
proc product_status;
run;
