-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
select * from m_action_log where service_type='BYA';// and 
//( tran_date >= to_date('2003-05-01','yyyy-mm-dd') and  tran_date <= to_date('2003-05-31','yyyy-mm-dd'));
//
//select * from smscdr where vsp_id = 'sgsms' and src_no = '09580' and msg_kind = '0' and  
//
//( transact_time >= to_date('2003-05-01','yyyy-mm-dd') and  transact_time <= to_date('2003-05-31','yyyy-mm-dd'))
//
//and service_id is null;

//select count(*) from smscdr where 
//transact_time >= to_date('2003-05-31','yyyy-mm-dd') ;//and 
//transact_time <= to_date('2002-10-31','yyyy-mm-dd');

//select count(*) from smscdr; 6615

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

//select * from smscdr where vsp_id = 'yhsms' and msg_kind = '0' and  
//
//( transact_time >= to_date('2003-05-01','yyyy-mm-dd') and  transact_time <= to_date('2003-05-31','yyyy-mm-dd'));

