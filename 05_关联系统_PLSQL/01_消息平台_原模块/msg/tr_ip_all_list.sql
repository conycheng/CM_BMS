-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE trigger Tr_ip_all_list
     AFTER INSERT ON ip_all_list
     FOR EACH ROW

DECLARE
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
	v_starttime := :new.start_time;
     	v_endtime := :new.end_time;
     	v_answertime := :new.answer_time;
     	v_callingno := :new.calling_no;
     	v_calledno := :new.called_no;
     	v_callstatus := :new.call_status;
     	
        v_calltime := Ceil((v_endtime - v_answertime)*24*60);
        if length(ltrim(rtrim(v_callingno)))=7 then
           v_balance :=v_calltime * 0.16;  --电信
        else
           v_balance :=v_calltime * 0.15;    --联通
        end if;
        if v_calledno='7998' then
           v_calledno := '99018';
        end if;
         -----插入ip_phone_list    
      	 INSERT INTO ip_phone_list(start_time,end_time,answer_time,calling_no,called_no,call_status,balance,call_time)
         VALUES (v_starttime, v_endtime, v_answertime,v_callingno,
                 v_calledno, v_callstatus, v_balance, v_calltime);

         

  EXCEPTION WHEN OTHERS THEN

    raise_application_error(-20007, 'error happen!');
    RETURN;
END Tr_ip_all_list;
