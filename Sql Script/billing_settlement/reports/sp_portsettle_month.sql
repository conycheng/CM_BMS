-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/* ***************************************
 *   该过程将m_portsettle_daily中的数据每月按端口，业务类型，
 *   公司统计当月的信息量，放入m_portsettle_month中
 *   
 *   create by kevin  2002.09.11
 **********************************8 */
 
CREATE OR REPLACE procedure sp_portsettle_month
(ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm'))
IS
  ls_sertypedescript  varchar2(50);
  ls_comtype  varchar2(10);
  ls_comid  varchar2(8);
  ls_calltype  varchar2(1);
  ls_termflag  varchar2(1);
  ls_msgtype   varchar2(6);
  ls_portid    varchar2(20);
  -- the error code
  n_sqlcode      number(10);
  v_errtext	     varchar2(200);

  CURSOR c_info IS
    SELECT com_id,com_type,ser_type,ser_type_desc,port_id,sum(amount)
    From m_portsettle_daily
      WHERE to_char(report_date,'yyyy.mm') = ls_date
       group by com_id,com_type,ser_type,ser_type_desc,port_id;
  l_count  number;
BEGIN
  l_count :=0;
  OPEN c_info;
  FETCH c_info INTO ls_comid,ls_comtype,ls_msgtype,ls_sertypedescript,ls_portid,l_count;
  WHILE c_info%FOUND LOOP

     Insert into m_portsettle_month(com_id,com_type,ser_type,ser_type_desc,port_id,settle_month,amount)
     Values(ls_comid,ls_comtype,ls_msgtype,ls_sertypedescript,ls_portid,ls_date,l_count);
     l_count :=0;

  FETCH c_info INTO ls_comid,ls_comtype,ls_msgtype,ls_sertypedescript,ls_portid,l_count;
  END LOOP;
  CLOSE c_info;

  commit;
  
EXCEPTION
  WHEN OTHERS THEN
  n_sqlcode := sqlcode;
  v_errtext := sqlerrm;
  rollback;
  insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  values
    ('sp_portsettle_month',n_sqlcode,v_errtext,sysdate);
  commit;
    raise_application_error(-20007, SQLERRM||'error happen!');
END sp_portsettle_month
;
/