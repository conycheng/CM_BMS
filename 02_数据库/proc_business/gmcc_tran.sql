-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************************************************
*  The function put BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/

CREATE OR REPLACE PROCEDURE gmcc_proc
 ( p_content  IN     varchar2,
   p_rtn      OUT    varchar2)
IS
    v_tran_type gmcc_tran.tran_type%TYPE;
    v_gsm_no    gmcc_tran.gsm_no%TYPE;
    v_content   varchar2(400);
    v_temp      varchar2(300);
BEGIN
  p_rtn := '00';
  v_tran_type := substr(p_content,1,1);
  v_gsm_no    := '139' || substr(p_content,4,7);
  if v_tran_type IN ('W','P','U') then 
     v_temp := 'SIM卡号: 89860' || substr(p_content,11,15)  || chr(13) || chr(10)|| '   IDD功能:' || substr(p_content,27,1) || '  用户名:' || substr(p_content, 28,34)  || chr(13) || chr(10)||'   地址:' || substr(p_content,62,36);
  end if;
  if v_tran_type = 'W' then
     v_content := '** 新开机 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='D' then
     v_content := '** 删除此号 **' || chr(13) || chr(10);
  end if;
  insert into gmcc_tran
  values('HKP',v_tran_type,v_gsm_no,' ','1',sysdate,sysdate,' ',v_content);
  commit;
END gmcc_proc;   
/
