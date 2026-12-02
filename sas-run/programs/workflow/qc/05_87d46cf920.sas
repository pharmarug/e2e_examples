/* 在 LOG 中记录环境信息 */
%put NOTE: SAS &sysvlong on &sysscpl, user &sysuserid;
%put NOTE: Run at &sysdate9 &systime;
proc setinit; run;
proc options option=(fmtsearch sasautos); run;
