-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_ip_all_list
is
     v_starttime      ip_phone_list.start_time%TYPE;
     v_endtime        ip_phone_list.end_time%TYPE;
     v_answertime     ip_phone_list.answer_time%TYPE;
     v_callingno      ip_phone_list.calling_no%TYPE;
     v_calledno       ip_phone_list.called_no%TYPE;
     v_callstatus     ip_phone_list.call_status%TYPE;

     v_balance        number(7,2);
     v_calltime       number(7,2);


 BEGIN

	-----取得ip_all_list的相关参数
	v_starttime := TO_DATE('7-01-2002 14:59:33','DD-MM-YYYY HH24:MI:SS');
     	v_endtime := TO_DATE('7-01-2002 14:59:36','DD-MM-YYYY HH24:MI:SS');
     	v_answertime := TO_DATE('7-01-2002 14:59:36','DD-MM-YYYY HH24:MI:SS');
     	v_callingno := '8629043';
     	v_calledno := '7998';
     	v_callstatus := null;
        --select start_time,end_time,answer_time,calling_no,called_no,call_status
        --into v_starttime,v_endtime,v_answertime,v_callingno,v_calledno,v_callstatus
        --from ip_all_list;
        v_calltime := Ceil((v_endtime - v_answertime)*24*60);
        if length(ltrim(rtrim(v_callingno)))=7 then
           v_balance :=v_calltime * 0.16;  --电信
        else
           v_balance :=v_calltime * 0.15;    --联通
        end if;

         -----插入ip_phone_list
      	 INSERT INTO ip_phone_list(start_time,end_time,answer_time,calling_no,called_no,call_status,balance,call_time)
         VALUES (v_starttime, v_endtime, v_answertime,v_callingno,
                 v_calledno, v_callstatus, v_balance, v_calltime);

         commit;

--  EXCEPTION WHEN OTHERS THEN
  --   rollback;
 --    raise_application_error(-20007, 'error happen!');
  --   RETURN;
END sp_ip_all_list;
/