-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
insert into m_action_send (select * from m_action_log 

where  not ( ( service_type='BYA' or service_id = 'YXBYSH') and port_id like '89598%' ) and

(  tran_date < to_date('2003-07-01','yyyy-mm-dd')));

commit ;

//
////delete from m_action_send;
////
////commit ;
//
//insert into m_action_send (select * from m_action_cancel 
//
//where not ( ( service_type='BYA' or service_id = 'YXBYSH') and port_id like '89598%' )
//
//and   not ( port_id like '89598%' )
//
// and modify_date >= to_date ('2003-06-01','yyyy-mm-dd'));
//
//commit ;

//and modify_date < to_date ('2003-07-01','yyyy-mm-dd');

//delete from m_action_send ; commit ;

//select to_date('2003-01-01','yyyy-mm-dd') from dual;



select * from m_action_log where ( service_type='BYA' or service_id = 'YXBYSH') and //port_id like '89598%' and

( tran_date >= to_date('2003-07-01','yyyy-mm-dd') and  tran_date < to_date('2003-08-01','yyyy-mm-dd'));
 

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