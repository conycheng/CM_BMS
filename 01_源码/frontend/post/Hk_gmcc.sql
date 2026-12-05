-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************************************************
*  The function put BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/

CREATE OR REPLACE PROCEDURE gmcc_proc
 ( p_content  IN     varchar2,
   p_rtn      IN OUT varchar2)
IS
   v_tran_type gmcc_tran.tran_type%TYPE;
   v_gsm_no    gmcc_tran.gsm_no%TYPE;
   v_content   varchar2(400);
   v_temp      varchar2(300);
BEGIN
  p_rtn := '00';
  v_tran_type := substr(p_content,1,1);
  if substr(p_content,4,3) = '229' then
     v_gsm_no    := '138' || substr(p_content,4,7);
  else
     v_gsm_no    := '139' || substr(p_content,4,7);
  end if;
  v_temp := 'SIM卡号: 89860' || substr(p_content,11,15)  || chr(13) || chr(10);
  if v_tran_type IN ('W','P','U', 'L') then 
     v_temp := v_temp || 'IDD功能:' || substr(p_content,27,1) ||' 来电号码显示:' || substr(p_content,28,1) ||' 来电转移:' || substr(p_content,29,1)|| chr(13) || chr(10) ||'用户名:' || substr(p_content, 30,34) || chr(13) || chr(10)||'地址:' || substr(p_content,64,36);
  end if;
  if v_tran_type IN ('A', 'E') then 
     v_temp := v_temp || '   金额:' || substr(p_content,26,10) ||' 来电号码显示:' || substr(p_content,28,1) ||' 来电转移:' || substr(p_content,29,1)|| chr(13) || chr(10) ||'用户名:' || substr(p_content, 30,34) || chr(13) || chr(10)||'地址:' || substr(p_content,64,36);
  end if;
  if v_tran_type = 'W' then
     v_content := '** 新开机 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='L' then
     v_content := '** 换卡重开机 **' || chr(13) || chr(10) || v_temp ||'　SIM　号: 89860' || substr(p_content,26,15);    
  elsif v_tran_type='A' then
     v_content := '** 重开此号 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='E' then
     v_content := '** 欠费重开 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='S' or v_tran_type='D' then
     v_content := '** 用户停机 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='N' then
     v_content := '** 欠费停机 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='P' then
     v_content := '** 更改个人资料 **' || chr(13) || chr(10) || v_temp;
  elsif v_tran_type='C' then
     v_content := '** 更改电话号码 **' || chr(13) || chr(10) || v_temp || '新号码: 139' || substr(p_content,26,7);
  else
     p_rtn := '-1';
  end if;
  if p_rtn = '00' then
     insert into gmcc_tran
     values('HKP',v_tran_type,v_gsm_no,' ','1',sysdate,sysdate,' ',v_content);
     commit;
  end if;
END gmcc_proc;   
/
