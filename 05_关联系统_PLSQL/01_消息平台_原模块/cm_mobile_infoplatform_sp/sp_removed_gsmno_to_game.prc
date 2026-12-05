-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_removed_gsmno_to_game --只会使用一次。无需再用 xuyongzhi@2003-09-11
is
cursor c_removed_gsmno is
   select gsm_no,service_type,port_id from m_fee_user
   where status='R';
c_removed_gsmno_det   c_removed_gsmno%ROWTYPE;
ls_gsm_no             varchar2(15);
ls_service_type          varchar2(10);
ls_port_id               varchar2(15);
ls_temp                varchar2(200);
ls_temp_no             number;
ls_response            varchar2(10);
ls_splitflag           number;
ls_service             varchar2(10);
ls_subservice          varchar2(10);
ls_comid            varchar2(30);
ls_ipaddress        varchar2(30);
ls_portid           varchar2(30);
ls_socketstr        varchar2(200);
begin
 open c_removed_gsmno;
 loop
   fetch c_removed_gsmno into c_removed_gsmno_det;
   exit when c_removed_gsmno%NOTFOUND;
   ls_gsm_no :=c_removed_gsmno_det.gsm_no;
   ls_service_type :=c_removed_gsmno_det.service_type;
   ls_port_id  := c_removed_gsmno_det.port_id;
   if (ls_service_type is not null) or ls_service_type <>'' then
           Select split_flag into ls_splitflag From g_service Where service_type=ls_service_type or alias=ls_service_type;
           if ls_splitflag>0 then
                ls_service :=Rtrim(substrb(ls_service_type,1,length(ls_service_type)-ls_splitflag));
                ls_subservice :=substrb(ls_service_type,length(ls_service_type)-ls_splitflag + 1,ls_splitflag);
           else
                ls_service :=ls_service_type;
                ls_subservice :=ls_service_type;
           end if;
           Select m.company_id,m.ipaddress,m.portid Into ls_comid,ls_ipaddress,ls_portid From g_gamecompany m,g_subservice g Where g.company_id=m.company_id and g.service_type=ls_service and g.sub_service=ls_subservice;
           ls_socketstr :=RPAD(ls_gsm_no,15)||RPAD(ls_port_id,10)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',50);
    --     dbms_output.put_line(ls_gsm_no);
    Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
      Values(seq_cancelid.nextval,ls_gsm_no,ls_port_id,ls_comid,ls_socketstr,ls_ipaddress,ls_portid,'N',sysdate);           --add by cony for 用户计费信息 at 2003-08-14        --cancel all service


   end if;
 end loop;
 close c_removed_gsmno;
 commit;

end sp_removed_gsmno_to_game;
/
