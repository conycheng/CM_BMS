-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_mlogic_test
(v_gsmno	IN  varchar2,
 v_dstno	IN  varchar2,
 v_actcode	IN  varchar2,
 v_socketstr	OUT varchar2,
 v_menu		OUT varchar2,
 v_respcode	OUT varchar2
 )
 is 
   ls_gsmno   varchar2(12);
   ls_destno  varchar2(11);
   ls_actcode varchar2(10);
 begin
   ls_gsmno  :=v_gsmno;
   ls_destno  :=v_dstno;
   ls_actcode :=upper(v_actcode);
   Insert into m_mot_log(sid,vsp_id,gsm_no,mo_flag,act_code,content,port_id)
   Values(m_motsid_seq.nextval,'devp',ls_gsmno,'MO',ls_actcode,ls_actcode,ls_destno);
   commit;
  
   if ls_actcode='GAME' then
      v_menu     :='欢迎来到中间件压力测试中心，输入B进行下一个测试。';
      v_socketstr:='*';
      v_respcode :='0';
   else
      v_menu     :='*';
      v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(Rtrim(Ltrim(substrb(ls_actcode,1,5))),5)||RPAD(' ',50);
      v_respcode :='0';
   end if;
   
 end;
/ 
