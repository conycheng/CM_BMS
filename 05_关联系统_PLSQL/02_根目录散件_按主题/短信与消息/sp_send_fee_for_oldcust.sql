-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--移动增值业务用户计费包发送（系统记录老用户）
--Create by cony chen 2003-07-04

CREATE OR REPLACE PROCEDURE sp_send_fee_for_oldcust 

(

)

is 
   cursor c_cust is 
   
   insert into m_action_send (select * from m_action_log where ( service_type='BYA' or service_id = 'YXBYSH') and port_id like '89598%' and

   ( tran_date <= to_date('2003-07-01','yyyy-mm-dd') ));//;and  tran_date <= to_date('2003-05-31','yyyy-mm-dd'));

   commit ;	

   select gsm_no,service_type,service_id,port_id 
   from m_action_send where status='A'; 
 
   ls_servicetype    varchar2(10); 
   ls_portid         varchar2(20); 
   ls_serviceid      varchar2(20); 
   ls_feetype        varchar2(3); 
   ls_feecode        varchar2(7); 
   ln_moflag         number; 
   ln_usertype       number; 
   ln_reg_delivery   number; 
   ls_respcode       varchar2(5); 
   ls_gsmno          varchar2(15); 
 
 begin 
   Open c_cust; 
   Loop 
   Fetch c_cust Into ls_gsmno,ls_servicetype,ls_serviceid,ls_portid; 
   EXIT when c_cust%NOTFOUND; 
     sp_get_feeparm_action(ls_servicetype,'Y',ls_portid,ls_serviceid,ls_feetype,ls_feecode,ln_moflag,ln_usertype,ln_reg_delivery,ls_respcode); 
     if ls_respcode='0' then 
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
        Values(sid_seq.nextval,'cmims','0',ls_portid,ls_gsmno,'发送计费包',ls_portid, 
        0,ls_serviceid,2,ls_feetype,ls_feecode,2,'N',sysdate,0,2); 
 
        insert into m_mwfee_send_log(gsm_no,service_type,port_id,settle_month,status,flag) 
        values(ls_gsmno,ls_servicetype,ls_portid,to_char(sysdate,'yyyy.mm'),'S','首发'); 
     end if; 
   End loop; 
   close c_cust; 
   commit; 
 exception WHEN OTHERS THEN 
  ROLLBACK; 
 end;;







insert into m_action_send (select * from m_action_log where ( service_type='BYA' or service_id = 'YXBYSH') and port_id like '89598%' and

( tran_date <= to_date('2003-07-01','yyyy-mm-dd') ));//;and  tran_date <= to_date('2003-05-31','yyyy-mm-dd'));

commit ;

//insert into m_mwfee_send_log(gsm_no,service_type,port_id,settle_month,status,flag) 

	//					     values(ls_gsmno,ls_servicetype,ls_portid,to_char(sysdate,'yyyy.mm'),'S','首发'); 

//select * from smscdr where vsp_id = 'sgsms' and src_no = '09580' and msg_kind = '0' and  
//
//( transact_time >= to_date('2003-05-01','yyyy-mm-dd') and  transact_time <= to_date('2003-05-31','yyyy-mm-dd'))
//
//and service_id is null;


//select * from m_mot_log where
//
//( tran_date >= to_date('2003-05-01','yyyy-mm-dd') and  tran_date <= to_date('2003-05-31','yyyy-mm-dd') )
//
//and ( act_code = 'BYA' OR act_code = 'SH' ) 
//
//AND ( 
//
//( SERVICE_ID = 'YXBYSH') OR 
//( SER_TYPE = 'YXBYSH') OR 
//( SERVICE_ID IS NULL ) OR 
//( SER_TYPE IS NULL) 
//
//);

//select count(*) from smscdr where src_no like '9580%' and vsp_id = 'yhsms' and msg_kind = '0' and  
//
//( transact_time >= to_date('2003-06-01','yyyy-mm-dd') and  transact_time <= to_date('2003-06-30','yyyy-mm-dd'));
//