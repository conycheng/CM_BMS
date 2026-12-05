-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*异地交台费的客户资料重传和客户交台费出CALL

   Create this trigger for '异地交台费'
     1999.08.25.30 by cony chen

*/
Create or Replace Trigger bms.af_ins_oth_ser_tran_post
  after insert ON bms.other_ser_tran_post
  for each row
  declare
     this_rowid    varchar2(20);
     this_respcode number;
     this_resptext varchar2(500);
     this_duedate  date;	
     this_pagclass varchar2(1);
     this_content  varchar2(60);		

begin
  
  if :new.ser_tran_type = '01' then
     sp_post_modify(:new.stn_id, :new.page_no, 'S', 'A','BMS', this_respcode, this_resptext);
  elsif :new.ser_tran_type = '02' then
     select due_date, pager_class into this_duedate, this_pagclass from gen_ser g, pag_ser_det psd, pager p, pager_model m ,pag_ser ps  where psd.cust_id = ps.cust_id and g.cust_id = ps.cust_id and ps.serial_no = p.serial_no and p.model_code = m.model_code and psd.stn_id = :new.stn_id and psd.page_no = :new.page_no;
	
	if this_pagclass = 'C'	then
	   this_content := '台费到期日' || to_char(this_duedate,'yyyy mm dd');
	else
	   this_content := '3388 ' || to_char(this_duedate,'yyyy mm dd');
	end if;
	
	sp_post_page(:new.stn_id, :new.page_no,this_content, 'N', 'N', 'A','BMS',this_respcode, this_resptext);	

  end if;

end;
/

alter Trigger bms.af_ins_oth_ser_tran_post compile;
alter Trigger bms.af_ins_oth_ser_tran_post enable;
