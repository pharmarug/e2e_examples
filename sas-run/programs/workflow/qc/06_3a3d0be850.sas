/* run_all.sas: 依赖关系只能靠人工维护顺序,
   改了 DM 后通常整个批次全部重跑 */
%include "&pgm./adam/adsl.sas";
%include "&pgm./adam/adae.sas";   /* 依赖 adsl */
%include "&pgm./adam/advs.sas";   /* 依赖 adsl */
%include "&pgm./tlf/t_dm.sas";
%include "&pgm./tlf/t_ae.sas";
%include "&pgm./tlf/f_km.sas";
