-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/* ***************************************
 *   该过程将m_msglog中的数据每天按端口，业务类型，
 *   公司统计当天的信息量，放入m_portsettle_daily中
 *   stn_id-->term_flag,sys_id-->call_type
 *   create by kevin  2002.09.11
 **********************************8 */

CREATE OR REPLACE procedure sp_portsettle_daily
 (ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS
  ls_sertypedescript  varchar2(50);
  ls_comtype  varchar2(10);
  ls_comid  varchar2(8);
  ls_calltype  varchar2(1);
  ls_termflag  varchar2(1);
  ls_msgtype   varchar2(6);
  ls_portid    varchar2(20);
  ld_date      date;

  CURSOR c_info IS
    SELECT com_id,sys_id,stn_id,msg_type,count(*) From m_msglog
      WHERE due_date>=ld_date and due_date<ld_date+1 and
            due_flag='Y' group by com_id,sys_id,stn_id,msg_type;
  cursor c_port(c_termflag varchar2,c_calltype varchar2) is
      Select port_id  From m_port Where call_type=c_calltype
                and term_flag=c_termflag;

  l_count  number;
BEGIN
  l_count :=0;
  select to_date(ls_date,'yyyy.mm.dd') into ld_date from dual;
  OPEN c_info;
  FETCH c_info INTO ls_comid,ls_calltype,ls_termflag,ls_msgtype,l_count;
  WHILE c_info%FOUND LOOP
    begin
     Select descript into ls_sertypedescript From m_sertype
     Where ser_type=ls_msgtype;
     open c_port(ls_termflag,ls_calltype);
     fetch c_port into ls_portid;
     close c_port;
/*     Select port_id into ls_portid From m_port Where call_type=ls_calltype
                and term_flag=ls_termflag;
*/
     Select Nvl(service_type,'null') into ls_comtype From m_company
     Where com_id=ls_comid;
     If ls_comtype='through' Then
        ls_comtype :='透传用户';
     Else
        ls_comtype :='普通用户';
     End if;
     Insert into m_portsettle_daily(com_id,com_type,ser_type,ser_type_desc,port_id,report_date,amount)
     Values(ls_comid,ls_comtype,ls_msgtype,ls_sertypedescript,ls_portid,ld_date,l_count);
     l_count :=0;
   exception WHEN NO_DATA_FOUND THEN
     l_count :=0;
   end;
  FETCH c_info INTO ls_comid,ls_calltype,ls_termflag,ls_msgtype,l_count;
  END LOOP;
  commit;
  CLOSE c_info;

EXCEPTION
  WHEN OTHERS THEN
  rollback;
    raise_application_error(-20007, SQLERRM||'error happen!');
END sp_portsettle_daily;
/



