-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set verify OFF
set serveroutput on
accept p_content prompt 'Enter content:'
variable v_rtn  varchar2(1)
exec gmcc_proc(&p_content, :v_rtn);
print v_rtn;
/

