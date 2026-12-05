-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_open_mo
( v_gsmno		      IN   VARCHAR2,
  v_actcode		    IN   VARCHAR2,
  v_destno		    IN   VARCHAR2,
  v_socketstr	    OUT  VARCHAR2,
  v_ipaddress	    OUT  VARCHAR2,
  v_portid		    OUT  VARCHAR2,
  v_respcode   	  OUT  VARCHAR2
 )
 IS
    ln_num			     number;
    ln_num_temp      number;
    ls_gsmno		     varchar2(15);
    ls_destno   	   varchar2(20);
    ls_service    	 varchar2(10);
    ls_comid      	 varchar2(5);
    ls_actcode    	 varchar2(140);
    ls_actioncode    varchar2(140);
    ls_servicetype   varchar2(10);
  	n_sqlcode      	 number(10);
  	v_errtext	       varchar2(200);
    ls_random        varchar2(12);
    ls_respcode      varchar2(2);
    ls_id            varchar2(12);
    ln_pid           number(9);
    ls_temp          varchar2(6);
    
    ls_fee_type       varchar2(2);
    ls_fee_code       varchar2(2);
    
    ls_dst_no         varchar2(21);
    ls_smscenterid    varchar2(21);
    
    ls_out_content    varchar2(140);
    ls_service_id     varchar2(140);
    
    ls_sid varchar2(8);    
    
 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_actioncode := Upper(rtrim(ltrim((v_actcode))));
    
    select m_motsid_seq.nextval into ls_sid from dual;
    
  Insert into mlogic_open_mo_log
  (sid,
  gsm_no,
  port_id,
  content,
  tran_date,
  flag,
  memo)
  Values
  (ls_sid,
  ls_gsmno,
  ls_destno,
  ls_actioncode,
  SYSDATE,
  NULL,
  NULL);
  COMMIT;
        
  v_ipaddress := '192.168.113.167';
  v_portid := '9999';
--       v_socketstr := '13809866606    8018606             AQD  '||RPAD(ln_pid,140);
--  v_socketstr := rpad(ls_gsmno,15)||rpad(ls_destno,20)||'AQD  '||rpad(ls_actioncode,140);
  v_socketstr := rpad(ls_gsmno,15)||rpad(ls_destno,20)||'AQD  '||rpad(ls_sid,140);
  v_respcode := '0';
--  v_respcode := '1';  
  return;
 end;
/
