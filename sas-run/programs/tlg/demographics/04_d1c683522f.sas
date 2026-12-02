data age_c;
  set age_s;
  length value $30;
  /* Mean (SD) 保留 1/2 位小数 */
  value = put(mean, 5.1) || ' (' || strip(put(sd, 6.2)) || ')';
  /* 中位数 (Q1 - Q3) */
  value2 = put(median, 5.1) || ' (' || strip(put(q1, 5.1))
           || ' - ' || strip(put(q3, 5.1)) || ')';
run;
