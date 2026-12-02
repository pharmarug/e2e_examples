/* SAS 没有直接对应的开源方案:
   - SAS Visual Analytics / SAS Studio 任务
   - 或 Stored Process + Web 页面
   参数由用户在界面上选择, 后台调用标准宏 */
%macro sp_demog(trt=, vars=);
  %t_dm(inds=adam.adsl, trtvar=&trt, vars=&vars);
%mend;
