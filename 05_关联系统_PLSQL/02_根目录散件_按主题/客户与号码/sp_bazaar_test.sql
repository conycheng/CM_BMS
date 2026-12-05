-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set verify off
set serveroutput on
accept p_sin_id     prompt 'Enter stn_id:'
accept p_page_no     prompt 'Enter page_no:'
accept p_password    prompt 'Enter  password :'
accept p_password_update prompt 'Enter password_update:'
variable v_due_date  varchar2(10)  
variable v_return_flag  varchar2(10)
variable v_return_text  varchar2(100)

exec bms.sp_bazaar_open(&p_sin_id, &p_page_no, &p_password,&p_password_update,:v_due_date,:v_return_flag,:v_return_text);

print v_due_date;
print v_return_flag;
print v_return_text;


