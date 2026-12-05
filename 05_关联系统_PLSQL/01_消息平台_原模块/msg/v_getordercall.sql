-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*
create view v_getordercall(证定分析)
作用：在证定分析时，判断可以点播的记录
*/
CREATE OR REPLACE VIEW v_getordercall AS
SELECT call_id,com_id,passwd,call_type,term_flag,stn_id,user_no,msg_type,content,due_flag,pay_flag,due_date
FROM m_ordermsg
WHERE (ask_time<SYSDATE AND (TRUNC(start_time)<=TRUNC(SYSDATE) AND TRUNC(SYSDATE)<=TRUNC(end_time))
AND sendtime=TRUNC(SYSDATE)-TRUNC(start_time)) ;


