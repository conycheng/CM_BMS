-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_send_dxl
(ls_text    out varchar2)
is
  ls_str      varchar2(200);
  ls_passwd   varchar2(9);
  ls_comid    varchar2(8);
  ls_gsmno    varchar2(13);
  ln_num1     number;
  ln_num2     number;
  ls_content  varchar2(100);
  ls_respcode varchar2(50);
  cursor c_com is
  select gsm_no,com_id from m_order_pffw where type='DXL';
begin
  open c_com;
  loop
      fetch c_com into ls_gsmno,ls_comid;
      exit when c_com%NOTFOUND;
      select passwd into ls_passwd from m_company where com_id=ls_comid;
      select nvl(sum(amount),0) into ln_num1 from m_portsettle_daily where com_id=ls_comid
      and to_char(report_date,'yyyy.mm.dd')>=to_char(sysdate - 1,'yyyy.mm.dd');
      select nvl(sum(amount),0) into ln_num2 from m_portsettle_daily where com_id=ls_comid
      and to_char(report_date,'yyyy.mm')=to_char((sysdate - 1),'yyyy.mm');
      ls_content :='尊敬的客户您好，贵公司昨天的短信量为：'||to_char(ln_num1)||'条，本月累计为：'||to_char(ln_num2)||'条。(润迅公司).';
      ls_str :='dxl01#'||ls_comid||'#'||ls_passwd||'#M#'||ls_gsmno||'#A00#'||ls_content;
      sp_cmis_proc_batch(ls_str,ls_respcode);
      if substr(ls_respcode,length(ls_respcode)-1)='00' then
         ls_text :=ls_respcode;
      else
         ls_text :='out error'||ls_respcode;
      end if;
  end loop;
  close c_com;

end;
/